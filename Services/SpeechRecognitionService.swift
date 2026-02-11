import AVFoundation
import Speech
import SwiftUI

// Thread-safe holder for recognition result - avoids dispatch queue assertion
private final class RecognitionResultHolder {
    private let lock = NSLock()
    private var _result: Result<String, Error>?
    private var _lastTranscription: String = ""
    
    var result: Result<String, Error>? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return _result
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            _result = newValue
        }
    }
    
    var lastTranscription: String {
        get {
            lock.lock()
            defer { lock.unlock() }
            return _lastTranscription
        }
    }
    
    func setFrom(result: SFSpeechRecognitionResult?, error: Error?) {
        lock.lock()
        defer { lock.unlock() }
        if let error = error {
            let nsError = error as NSError
            _result = nsError.code == 216 ? .success("") : .failure(error)
        } else if let result = result {
            let text = result.bestTranscription.formattedString
            _lastTranscription = text
            _result = .success(text)
        } else {
            _result = .success("")
        }
    }
    
    func updatePartial(result: SFSpeechRecognitionResult?) {
        lock.lock()
        defer { lock.unlock() }
        if let result = result {
            _lastTranscription = result.bestTranscription.formattedString
        }
    }
    
    func reset() {
        lock.lock()
        defer { lock.unlock() }
        _result = nil
        _lastTranscription = ""
    }
}

// MARK: - Nonisolated Helpers (callbacks must not inherit MainActor - they run on realtime/background queues)
// See: AVAudioEngine.installTap = realtime audio queue; SFSpeechRecognizer callback = framework-chosen background queue

private nonisolated func installAudioTap(
    request: SFSpeechAudioBufferRecognitionRequest,
    inputNode: AVAudioInputNode,
    format: AVAudioFormat
) {
    inputNode.installTap(onBus: 0, bufferSize: 2048, format: format) { buffer, _ in
        request.append(buffer)
    }
}

/// Sendable wrapper to safely pass transcription delivery across isolation boundaries.
private final class TranscriptionDeliverer: @unchecked Sendable {
    weak var service: SpeechRecognitionService?
    func deliver(_ text: String) {
        Task { @MainActor in
            service?.finishAutoStopRecording(transcription: text)
        }
    }
    func deliverError(_ message: String, fallbackText: String) {
        Task { @MainActor in
            service?.finishAutoStopRecordingWithError(message: message, transcription: fallbackText)
        }
    }
}

private nonisolated func makeRecognitionCallback(
    holder: RecognitionResultHolder,
    deliverer: TranscriptionDeliverer
) -> (SFSpeechRecognitionResult?, Error?) -> Void {
    return { result, error in
        if let result = result {
            holder.updatePartial(result: result)
            if result.isFinal {
                let text = result.bestTranscription.formattedString
                deliverer.deliver(text)
            }
        } else if let error = error {
            let nsError = error as NSError
            let text = nsError.code == 216 ? "" : holder.lastTranscription
            // Show friendly message instead of system "internet required" when using on-device
            let friendlyMessage = "Speech recognition didn't work. Try again."
            deliverer.deliverError(friendlyMessage, fallbackText: text)
        }
    }
}

// MARK: - Speech Recognition Service
@MainActor
final class SpeechRecognitionService: ObservableObject {
    static let shared = SpeechRecognitionService()
    
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private let resultHolder = RecognitionResultHolder()
    
    @Published var isRecording = false
    @Published var errorMessage: String?
    @Published var authorizationStatus: SFSpeechRecognizerAuthorizationStatus = .notDetermined
    /// True only when an on-device recognizer exists and is available (offline speech recognition can run).
    @Published var isOfflineSpeechAvailable: Bool = false
    
    private var autoStopCompletion: ((String) -> Void)?
    private let autoStopLock = NSLock()
    private var hasAutoStopCompleted = false
    
    /// Locales to try for on-device (offline) recognition; en-US/en-GB are commonly downloaded.
    private static let preferredOfflineLocales: [Locale] = [
        Locale(identifier: "en-US"),
        Locale(identifier: "en-GB"),
        Locale.current
    ]
    
    private init() {
        speechRecognizer = Self.recognizerSupportingOnDevice()
        updateOfflineAvailability()
    }
    
    /// Picks a recognizer that supports on-device recognition only. Returns nil if none available (no server fallback).
    private static func recognizerSupportingOnDevice() -> SFSpeechRecognizer? {
        for locale in preferredOfflineLocales {
            guard let recognizer = SFSpeechRecognizer(locale: locale) else { continue }
            if recognizer.supportsOnDeviceRecognition {
                return recognizer
            }
        }
        return nil
    }
    
    private func updateOfflineAvailability() {
        isOfflineSpeechAvailable = speechRecognizer?.supportsOnDeviceRecognition == true && speechRecognizer?.isAvailable == true
    }
    
    /// Ensure we have a recognizer that is available (re-check before starting; helps when going offline).
    private func ensureRecognizerAvailable() {
        if speechRecognizer?.isAvailable == true {
            updateOfflineAvailability()
            return
        }
        speechRecognizer = Self.recognizerSupportingOnDevice()
        updateOfflineAvailability()
    }
    
    /// Re-check on-device availability (e.g. after user returns from Settings after downloading dictation language). Call when app becomes active so the record button updates automatically.
    func refreshOfflineAvailability() {
        speechRecognizer = Self.recognizerSupportingOnDevice()
        updateOfflineAvailability()
    }
    
    // MARK: - Authorization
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
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                SFSpeechRecognizer.requestAuthorization { [weak self] newStatus in
                    Task { @MainActor in
                        guard let self else { return }
                        self.authorizationStatus = newStatus
                        switch newStatus {
                        case .authorized:
                            break
                        case .denied:
                            self.errorMessage = "Speech recognition was denied."
                        case .restricted:
                            self.errorMessage = "Speech recognition is restricted."
                        case .notDetermined:
                            break
                        @unknown default:
                            break
                        }
                        continuation.resume()
                    }
                }
            }
            guard authorizationStatus == .authorized else { return false }
        @unknown default:
            return false
        }
        
        // Note: Microphone permission is requested automatically when we first use the audio engine.
        // Explicit requestRecordPermission can leak its continuation on simulator/Mac, causing EXC_BREAKPOINT.
        
        updateOfflineAvailability()
        return true
    }
    
    // MARK: - Recording
    /// Start recording with auto-stop when user finishes speaking. Calls completion with transcribed text. Uses only on-device (offline) recognition.
    func startRecordingWithAutoStop(onFinalTranscription: @escaping (String) -> Void) throws {
        ensureRecognizerAvailable()
        guard let speechRecognizer = speechRecognizer, speechRecognizer.supportsOnDeviceRecognition, speechRecognizer.isAvailable else {
            throw SpeechRecognitionError.onDeviceNotAvailable
        }
        
        recognitionTask?.cancel()
        recognitionTask = nil
        resultHolder.reset()
        autoStopCompletion = onFinalTranscription
        hasAutoStopCompleted = false
        
        // Ensure clean state - stop engine and remove any existing tap before restarting
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        
        let audioSession = AVAudioSession.sharedInstance()
        try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        // Use .defaultToSpeaker and .allowBluetooth - avoid mixWithOthers for cleaner mic capture
        try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothHFP])
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            throw SpeechRecognitionError.requestCreationFailed
        }
        
        recognitionRequest.shouldReportPartialResults = true  // Get results as user speaks, enables auto-stop on final
        recognitionRequest.addsPunctuation = false
        recognitionRequest.requiresOnDeviceRecognition = true  // We only use on-device recognizers; keeps app 100% offline.
        
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.inputFormat(forBus: 0)
        guard recordingFormat.sampleRate > 0, recordingFormat.channelCount > 0 else {
            throw SpeechRecognitionError.audioFormatInvalid
        }
        
        // Use nonisolated helper - tap callback runs on realtime audio queue, must not be MainActor-isolated
        installAudioTap(request: recognitionRequest, inputNode: inputNode, format: recordingFormat)
        
        audioEngine.prepare()
        try audioEngine.start()
        
        // Use nonisolated helper - recognition callback runs on framework-chosen background queue
        let deliverer = TranscriptionDeliverer()
        deliverer.service = self
        let callback = makeRecognitionCallback(holder: resultHolder, deliverer: deliverer)
        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest, resultHandler: callback)
        
        isRecording = true
        errorMessage = nil
        
        // Timeout: stop after 8 seconds if no final result (user may not have spoken)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            if self.isRecording && !self.hasAutoStopCompleted {
                self.finishAutoStopRecording(transcription: resultHolder.lastTranscription)
            }
        }
    }
    
    fileprivate func finishAutoStopRecording(transcription: String) {
        finishAutoStopRecordingInternal(transcription: transcription, errorMessage: nil)
    }
    
    fileprivate func finishAutoStopRecordingWithError(message: String, transcription: String) {
        finishAutoStopRecordingInternal(transcription: transcription, errorMessage: message)
    }
    
    private func finishAutoStopRecordingInternal(transcription: String, errorMessage: String?) {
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
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        
        if let errorMessage = errorMessage {
            self.errorMessage = errorMessage
        }
        if let completion = completion {
            Task { @MainActor in
                completion(transcription)
            }
        }
    }
    
    func stopRecording() async throws -> String {
        guard isRecording else {
            throw SpeechRecognitionError.notRecording
        }
        
        isRecording = false
        resultHolder.result = nil
        
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        
        for _ in 0..<50 {
            if let result = resultHolder.result {
                resultHolder.result = nil
                switch result {
                case .success(let text):
                    return text
                case .failure(let error):
                    throw error
                }
            }
            try await Task.sleep(nanoseconds: 100_000_000)
        }
        
        resultHolder.result = nil
        return ""
    }
    
    /// Stop recording manually (e.g. when user taps stop) and return the best transcription so far
    func stopRecordingManually() {
        guard isRecording else { return }
        finishAutoStopRecording(transcription: resultHolder.lastTranscription)
    }
    
    func cancelRecording() {
        if isRecording {
            finishAutoStopRecording(transcription: "")
        }
    }
}

// MARK: - Errors
enum SpeechRecognitionError: LocalizedError {
    case recognizerUnavailable
    case onDeviceNotAvailable
    case requestCreationFailed
    case notRecording
    case audioFormatInvalid
    
    var errorDescription: String? {
        switch self {
        case .recognizerUnavailable:
            return "Speech recognition isn't available right now. Try again in a moment."
        case .onDeviceNotAvailable:
            return "Offline speech recognition isn't available. To use it without internet: enable Dictation and download your language in Settings → General → Keyboard → Dictation Languages. Some devices don't support offline recognition."
        case .requestCreationFailed:
            return "Could not create recognition request."
        case .notRecording:
            return "Not currently recording."
        case .audioFormatInvalid:
            return "Microphone is not ready. Try again in a moment."
        }
    }
}
