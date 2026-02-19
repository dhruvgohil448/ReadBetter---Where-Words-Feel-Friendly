@preconcurrency import AVFoundation
@preconcurrency import Speech
import SwiftUI

/// Thread-safe bridge between realtime/background audio callbacks and MainActor UI code.
///
/// Why this exists:
/// - `AVAudioEngine` tap callbacks run on a realtime queue.
/// - `SFSpeechRecognizer` callbacks are not guaranteed to run on the main queue.
/// - `SpeechRecognitionService` is `@MainActor`.
///
/// This holder lets background callbacks publish partial/final values without directly
/// touching actor-isolated state.
private final class RecognitionResultHolder {
    private let lock = NSLock()
    private var storedResult: Result<String, Error>?
    private var storedLastTranscription: String = ""
    
    var lastTranscription: String {
        lock.lock()
        defer { lock.unlock() }
        return storedLastTranscription
    }
    
    func reset() {
        lock.lock()
        defer { lock.unlock() }
        storedResult = nil
        storedLastTranscription = ""
    }
    
    func updatePartial(_ result: SFSpeechRecognitionResult) {
        lock.lock()
        defer { lock.unlock() }
        storedLastTranscription = result.bestTranscription.formattedString
    }
    
    func storeFinal(_ text: String) {
        lock.lock()
        defer { lock.unlock() }
        storedLastTranscription = text
        storedResult = .success(text)
    }
    
    func storeError(_ error: Error) {
        lock.lock()
        defer { lock.unlock() }
        let nsError = error as NSError
        if nsError.code == 216 {
            // 216 can happen on cancellation/end of stream; treat as empty transcription.
            storedResult = .success("")
        } else {
            storedResult = .failure(error)
        }
    }
    
    func consumeResult() -> Result<String, Error>? {
        lock.lock()
        defer { lock.unlock() }
        let value = storedResult
        storedResult = nil
        return value
    }
}

/// Wraps the recognition result handler so it can be captured by the queue closure without Sendable.
private final class ResultHandlerBox: @unchecked Sendable {
    let handler: (SFSpeechRecognitionResult?, Error?) -> Void
    init(_ handler: @escaping (SFSpeechRecognitionResult?, Error?) -> Void) {
        self.handler = handler
    }
}

/// Holds result of AV setup. Queue writes via store(); MainActor reads via take() after awaiting.
/// Only Void is sent across the continuation; no non-Sendable values in the resumed closure.
private final class RecordingSetupBox: @unchecked Sendable {
    private let lock = NSLock()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?

    func store(request: SFSpeechAudioBufferRecognitionRequest, task: SFSpeechRecognitionTask) {
        lock.lock()
        defer { lock.unlock() }
        self.request = request
        self.task = task
    }

    func take() -> (SFSpeechAudioBufferRecognitionRequest, SFSpeechRecognitionTask)? {
        lock.lock()
        defer { lock.unlock() }
        guard let r = request, let t = task else { return nil }
        request = nil
        task = nil
        return (r, t)
    }
}

// MARK: - Speech Recognition Service
//
// This class is the single entry point for pronunciation recording.
//
// Expected usage from UI:
// 1) `await requestAuthorization()`
// 2) `startRecordingWithAutoStop { transcription in ... }`
// 3) Optionally `stopRecordingManually()` if user taps Stop early.
//
// Important behavior:
// - `onFinalTranscription` is delivered on MainActor.
// - Auto-stops on final result or timeout.
// - Ignores duplicate stop signals.
//
// Historical crash fixes in this file:
// - TCC permission callback touching `@MainActor` state off-main.
// - Realtime audio tap callback created inside a MainActor-isolated context.
//   Both caused `_swift_task_checkIsolatedSwift` / dispatch queue assertions.
//
// Historic issue summary (what crashed, fix, outcome):
// 1) Permission phase crash
//    - Symptom: EXC_BREAKPOINT in `_swift_task_checkIsolatedSwift` while requesting permission.
//    - Cause:
//      `SpeechRecognitionService` is `@MainActor`, so stored properties and isolated methods require
//      execution on MainActor's serial executor. `SFSpeechRecognizer.requestAuthorization` invokes its
//      callback on a framework-managed queue (not guaranteed MainActor). Mutating actor-isolated state
//      inside that callback performs an executor hop violation. Under Swift runtime isolation checks this
//      traps via `_swift_task_checkIsolatedSwift` and often surfaces with `dispatch_assert_queue`.
//    - Fix: Callback now only resumes continuation; MainActor state mutation happens after `await`.
//    - Outcome: no more queue assertion when first tapping mic for permission.
//
// 2) Recording start crash (audio tap)
//    - Symptom: EXC_BREAKPOINT on `RealtimeMessenger.mServiceQueue` in `installTap` callback.
//    - Cause: `startRecordingWithAutoStop` is `@MainActor`, and an inline tap closure created there
//      can inherit MainActor isolation. `AVAudioEngine` executes that tap on a realtime audio queue
//      (not MainActor). Realtime tap delivery does not perform actor hopping; callback executes where
//      audio engine schedules it. If the closure is actor-isolated, runtime executor preconditions fail.
//      This is especially strict on realtime paths where queue affinity is fixed by the audio subsystem.
//    - Fix: Tap installation moved to `nonisolated` helper; callback never touches MainActor state.
//    - Outcome: tap callback executes safely on realtime queue.
//
// 3) Recording callback crash (recognition result handler)
//    - Symptom: Same isolation assertion during recognition result delivery.
//    - Cause: The recognition result handler closure could inherit MainActor isolation from its
//      creation context, but `SFSpeechRecognizer` invokes handlers on framework-managed background
//      queues. Closure executor expectation (MainActor) and callback executor (background queue) diverge.
//      Any isolated access in that handler triggers the same runtime isolation assertion pathway.
//    - Fix: Result handler moved to `nonisolated`; hops to MainActor only for final state updates.
//    - Outcome: recognition events no longer trigger actor isolation assertions.
//
// Technical concurrency rule applied throughout:
// - Realtime/background callbacks must be nonisolated and side-effect minimal.
// - Actor-isolated mutation is explicit (`Task { @MainActor ... }`) at handoff boundaries only.
// - Do not rely on callback thread assumptions from ObjC/AVFoundation APIs for actor correctness.
//
// 4) unsafeForcedSync / AVAudioBuffer warnings
//    - Symptom: "unsafeForcedSync called from Swift Concurrent context", mDataByteSize (0) warnings, EXC_BREAKPOINT.
//    - Cause: AVFoundation/Speech perform internal sync waits; when invoked from a Swift async context they trigger
//      concurrency warnings. Empty or transitional audio buffers can have zero byte size and must not be appended.
//    - Fix: Run all synchronous AV setup (session, engine start, tap install) on a dedicated serial DispatchQueue
//      so it never runs on the Swift cooperative executor. Use larger tap buffer and strict zero-byte guard.
@MainActor
final class SpeechRecognitionService: ObservableObject {
    static let shared = SpeechRecognitionService()
    
    /// Serial queue for AV setup so AVFoundation's internal sync calls don't run in Swift concurrent context.
    private static let audioSetupQueue = DispatchQueue(label: "SpeechRecognition.audioSetup", qos: .userInitiated)
    
    // MARK: Dependencies
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private let resultHolder = RecognitionResultHolder()
    
    // MARK: Observable state
    @Published var isRecording = false
    @Published var errorMessage: String?
    @Published var authorizationStatus: SFSpeechRecognizerAuthorizationStatus = .notDetermined

    var isMicAccessDenied: Bool {
        authorizationStatus == .denied || authorizationStatus == .restricted
    }
    
    // MARK: Recording coordination
    private var autoStopCompletion: ((String) -> Void)?
    private let autoStopLock = NSLock()
    private var hasAutoStopCompleted = false
    private var hasInstalledInputTap = false
    
    private let recordingTimeoutNanoseconds: UInt64 = 8_000_000_000
    
    // MARK: Lifecycle
    private init() {
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
            ?? SFSpeechRecognizer(locale: Locale.current)
            ?? SFSpeechRecognizer()
    }
    
    // MARK: - Authorization
    /// Requests speech recognition authorization if needed.
    ///
    /// Call this before starting a recording session.
    /// Returns `true` only when speech recognition is authorized.
    ///
    /// Gotcha:
    /// `SFSpeechRecognizer.requestAuthorization` callback is not main-thread guaranteed.
    /// Do not mutate MainActor state inside that callback.
    func requestAuthorization() async -> Bool {
        let status = SFSpeechRecognizer.authorizationStatus()
        authorizationStatus = status
        
        switch status {
        case .authorized:
            break
        case .denied:
            errorMessage = "Speech recognition was denied."
            return false
        case .restricted:
            errorMessage = "Speech recognition is restricted on this device."
            return false
        case .notDetermined:
            let newStatus = await withCheckedContinuation { (continuation: CheckedContinuation<SFSpeechRecognizerAuthorizationStatus, Never>) in
                SFSpeechRecognizer.requestAuthorization { resolvedStatus in
                    continuation.resume(returning: resolvedStatus)
                }
            }
            authorizationStatus = newStatus
            switch newStatus {
            case .authorized:
                break
            case .denied:
                errorMessage = "Speech recognition was denied."
            case .restricted:
                errorMessage = "Speech recognition is restricted."
            case .notDetermined:
                break
            @unknown default:
                break
            }
            guard authorizationStatus == .authorized else { return false }
        @unknown default:
            return false
        }
        
        // Microphone permission is requested automatically by AVAudioEngine on first capture.
        // Explicit requestRecordPermission can be problematic on simulator/Mac playground context.
        
        return true
    }
    
    // MARK: - Recording
    /// Starts recording and auto-stops when speech is finalized or when timeout is reached.
    ///
    /// AV setup runs on a dedicated serial queue to avoid "unsafeForcedSync from Swift Concurrent context".
    ///
    /// - Parameter onFinalTranscription: Called on MainActor exactly once with the best transcription.
    /// - Throws: `SpeechRecognitionError` for setup failures.
    ///
    /// When to call:
    /// - After `requestAuthorization()` returns `true`.
    /// - When user taps the mic button to begin a pronunciation attempt.
    func startRecordingWithAutoStop(onFinalTranscription: @escaping (String) -> Void) async throws {
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            throw SpeechRecognitionError.recognizerUnavailable
        }
        
        prepareForNewRecording(onFinalTranscription: onFinalTranscription)
        
        let engine = audioEngine
        let inputNode = engine.inputNode
        let format = inputNode.inputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            throw SpeechRecognitionError.audioFormatInvalid
        }
        
        let holder = resultHolder
        let resultHandlerBox = ResultHandlerBox(makeRecognitionResultHandler(holder: holder))
        
        let resultBox = RecordingSetupBox()
        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                Self.audioSetupQueue.async {
                    do {
                        try Self.configureAudioSessionForRecordingImpl()
                        let request = SFSpeechAudioBufferRecognitionRequest()
                        request.shouldReportPartialResults = true
                        request.addsPunctuation = false
                        Self.installInputTapImpl(on: inputNode, request: request, format: format)
                        engine.prepare()
                        try engine.start()
                        let task = speechRecognizer.recognitionTask(with: request, resultHandler: resultHandlerBox.handler)
                        resultBox.store(request: request, task: task)
                        DispatchQueue.main.async {
                            continuation.resume(returning: ())
                        }
                    } catch {
                        DispatchQueue.main.async {
                            continuation.resume(throwing: error)
                        }
                    }
                }
            }
            let (request, task) = resultBox.take()!
            recognitionRequest = request
            recognitionTask = task
            hasInstalledInputTap = true
            isRecording = true
            errorMessage = nil
            scheduleAutoStopTimeout(holder: holder)
        } catch {
            cleanupAfterStartFailure()
            throw error
        }
    }
    
    // MARK: - Public stop controls
    /// Stops recording immediately and forwards the best partial transcription so far.
    ///
    /// Call this when user taps Stop while recording.
    /// Safe to call repeatedly.
    ///
    /// Gotcha:
    /// This does not wait for a final recognition event from Apple APIs.
    /// It returns whatever has been captured so far.
    func stopRecordingManually() {
        guard isRecording else { return }
        finishAutoStopRecording(transcription: resultHolder.lastTranscription)
    }
    
    /// Cancels recording and emits an empty transcription.
    ///
    /// Call this when the current attempt should be discarded.
    func cancelRecording() {
        guard isRecording else { return }
        finishAutoStopRecording(transcription: "")
    }
    
    // MARK: - Legacy API (currently not used by WordReadingView)
    /// Legacy stop API that waits briefly for a terminal result.
    ///
    /// Prefer `startRecordingWithAutoStop` + completion or `stopRecordingManually()`
    /// in new code.
    ///
    /// - Returns: Final/partial transcription, or empty string if nothing was captured.
    /// - Throws: `SpeechRecognitionError.notRecording` or recognizer errors.
    func stopRecording() async throws -> String {
        guard isRecording else {
            throw SpeechRecognitionError.notRecording
        }
        
        isRecording = false
        
        audioEngine.stop()
        removeInputTapIfNeeded()
        recognitionRequest?.endAudio()
        
        for _ in 0..<50 {
            if let result = resultHolder.consumeResult() {
                switch result {
                case .success(let text):
                    return text
                case .failure(let error):
                    throw error
                }
            }
            try await Task.sleep(nanoseconds: 100_000_000)
        }
        
        return ""
    }
    
    // MARK: - Setup helpers
    private func prepareForNewRecording(onFinalTranscription: @escaping (String) -> Void) {
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        resultHolder.reset()
        autoStopCompletion = onFinalTranscription
        hasAutoStopCompleted = false
        
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        removeInputTapIfNeeded()
    }
    
    private func configureAudioSessionForRecording() throws {
        try Self.configureAudioSessionForRecordingImpl()
    }
    
    /// Runs on audioSetupQueue; must not touch actor state.
    private nonisolated static func configureAudioSessionForRecordingImpl() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        try audioSession.setCategory(
            .playAndRecord,
            mode: .default,
            options: [.defaultToSpeaker, .allowBluetoothHFP]
        )
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    }
    
    private func makeRecognitionRequest() throws -> SFSpeechAudioBufferRecognitionRequest {
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.addsPunctuation = false
        recognitionRequest = request
        return request
    }
    
    private func scheduleAutoStopTimeout(holder: RecognitionResultHolder) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: recordingTimeoutNanoseconds)
            if self.isRecording && !self.hasAutoStopCompleted {
                self.finishAutoStopRecording(transcription: holder.lastTranscription)
            }
        }
    }
    
    private func cleanupAfterStartFailure() {
        isRecording = false
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        // Always remove tap (safe no-op if none); async start may fail after tap was installed on queue.
        audioEngine.inputNode.removeTap(onBus: 0)
        hasInstalledInputTap = false
    }
    
    private func removeInputTapIfNeeded() {
        guard hasInstalledInputTap else { return }
        audioEngine.inputNode.removeTap(onBus: 0)
        hasInstalledInputTap = false
    }
    
    // MARK: - Nonisolated realtime callbacks
    //
    // These methods intentionally remain nonisolated to avoid inheriting MainActor
    // isolation in closures that run on realtime/background queues.
    private nonisolated func installInputTap(
        on inputNode: AVAudioInputNode,
        request: SFSpeechAudioBufferRecognitionRequest,
        format: AVAudioFormat
    ) {
        Self.installInputTapImpl(on: inputNode, request: request, format: format)
    }
    
    /// Tap implementation used from both actor and audioSetupQueue. Uses larger buffer and strict zero-byte guard.
    private nonisolated static func installInputTapImpl(
        on inputNode: AVAudioInputNode,
        request: SFSpeechAudioBufferRecognitionRequest,
        format: AVAudioFormat
    ) {
        let bufferSize: AVAudioFrameCount = 4096
        inputNode.installTap(onBus: 0, bufferSize: bufferSize, format: format) { buffer, _ in
            // Skip zero-byte buffers to avoid "mDataByteSize (0) should be non-zero" and EXC_BREAKPOINT.
            guard buffer.frameLength > 0 else { return }
            let bytesPerFrame = format.streamDescription.pointee.mBytesPerFrame
            guard bytesPerFrame > 0, buffer.frameLength * UInt32(bytesPerFrame) > 0 else { return }
            request.append(buffer)
        }
    }
    
    private nonisolated func makeRecognitionResultHandler(
        holder: RecognitionResultHolder
    ) -> (SFSpeechRecognitionResult?, Error?) -> Void {
        { [weak self] result, error in
            guard let self else { return }
            
            if let result = result {
                holder.updatePartial(result)
                
                if result.isFinal {
                    let text = result.bestTranscription.formattedString
                    holder.storeFinal(text)
                    self.finishAutoStopRecordingFromBackground(text)
                }
            } else if let error = error {
                holder.storeError(error)
                let nsError = error as NSError
                let text = nsError.code == 216 ? "" : holder.lastTranscription
                self.finishAutoStopRecordingFromBackground(text)
            }
        }
    }
    
    private nonisolated func finishAutoStopRecordingFromBackground(_ transcription: String) {
        Task { @MainActor [weak self] in
            self?.finishAutoStopRecording(transcription: transcription)
        }
    }
    
    // MARK: - Finalization
    /// Completes a recording session exactly once and forwards transcription to the caller.
    private func finishAutoStopRecording(transcription: String) {
        autoStopLock.lock()
        guard !hasAutoStopCompleted else {
            autoStopLock.unlock()
            return
        }
        hasAutoStopCompleted = true
        let completion = autoStopCompletion
        autoStopCompletion = nil
        autoStopLock.unlock()
        
        isRecording = false
        audioEngine.stop()
        removeInputTapIfNeeded()
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        
        if let completion = completion {
            Task { @MainActor in
                completion(transcription)
            }
        }
    }
}

// MARK: - Errors
/// Recoverable errors surfaced by `SpeechRecognitionService`.
enum SpeechRecognitionError: LocalizedError {
    case recognizerUnavailable
    case requestCreationFailed
    case notRecording
    case audioFormatInvalid
    
    var errorDescription: String? {
        switch self {
        case .recognizerUnavailable:
            return "Speech recognition is not available. Check your connection and try again."
        case .requestCreationFailed:
            return "Could not create recognition request."
        case .notRecording:
            return "Not currently recording."
        case .audioFormatInvalid:
            return "Microphone is not ready. Try again in a moment."
        }
    }
}
