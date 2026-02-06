import AVFoundation
import SwiftUI

// MARK: - Audio Session Manager (TTS playback)
@MainActor
final class AudioSessionManager {
    static let shared = AudioSessionManager()
    
    private init() {}
    
    /// Configure audio session for playback (TTS)
    func configureForPlayback() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothHFP, .mixWithOthers])
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Audio session playback configuration error: \(error)")
        }
    }
    
}

// MARK: - Speech Service (Text-to-Speech)
@MainActor
final class SpeechService: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = SpeechService()
    
    private let synthesizer = AVSpeechSynthesizer()
    private let audioManager = AudioSessionManager.shared
    
    // Completion handler for waiting on speech to finish
    private var speechCompletionHandler: (() -> Void)?
    private var speechContinuation: CheckedContinuation<Void, Never>?
    
    @Published var isSpeaking = false
    @Published var errorMessage: String?
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = true
        }
    }
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            let handler = self.speechCompletionHandler
            let cont = self.speechContinuation
            self.speechCompletionHandler = nil
            self.speechContinuation = nil  // Nil before resume to prevent double-resume if both didFinish/didCancel fire
            handler?()
            cont?.resume()
        }
    }
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            let handler = self.speechCompletionHandler
            let cont = self.speechContinuation
            self.speechCompletionHandler = nil
            self.speechContinuation = nil  // Nil before resume to prevent double-resume
            handler?()
            cont?.resume()
        }
    }
    
    override private init() {
        super.init()
        synthesizer.delegate = self
    }
    
    // MARK: - Speak Text
    func speak(_ text: String, rate: Float = 0.45, pitch: Float = 1.0, volume: Float = 1.0) {
        // Configure audio session for playback
        audioManager.configureForPlayback()
        
        // Stop any current speech
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        utterance.volume = volume
        
        // Try to get the best available voice
        if let voice = AVSpeechSynthesisVoice(language: "en-US") {
            utterance.voice = voice
        }
        
        // Add slight pauses for better comprehension
        utterance.preUtteranceDelay = 0.1
        utterance.postUtteranceDelay = 0.1
        
        synthesizer.speak(utterance)
    }
    
    // MARK: - Speak with Completion Handler
    func speakWithCompletion(_ text: String, rate: Float = 0.45, pitch: Float = 1.0, volume: Float = 1.0, completion: @escaping () -> Void) {
        // Store completion handler to be called when speech finishes
        speechCompletionHandler = completion
        speak(text, rate: rate, pitch: pitch, volume: volume)
    }
    
    // MARK: - Speak and Wait (Async)
    func speakAndWait(_ text: String, rate: Float = 0.45, pitch: Float = 1.0, volume: Float = 1.0) async {
        // Configure audio session for playback
        audioManager.configureForPlayback()
        
        // Stop any current speech
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        utterance.volume = volume
        
        // Try to get the best available voice
        if let voice = AVSpeechSynthesisVoice(language: "en-US") {
            utterance.voice = voice
        }
        
        // Add slight pauses for better comprehension
        utterance.preUtteranceDelay = 0.05
        utterance.postUtteranceDelay = 0.05
        
        await withCheckedContinuation { continuation in
            self.speechContinuation = continuation
            self.synthesizer.speak(utterance)
        }
    }
    
    // MARK: - Speak Slowly (for learning)
    func speakSlowly(_ text: String) {
        speak(text, rate: 0.3, pitch: 1.0)
    }
    
    // MARK: - Speak Syllables Sequentially (Fixed - waits for each syllable to complete)
    func speakSyllables(_ syllables: [String], delayBetween: Double = 0.3, completion: (@MainActor () -> Void)? = nil) {
        Task { @MainActor in
            for syllable in syllables {
                // Wait for each syllable to finish speaking before moving to the next
                await self.speakAndWait(syllable, rate: 0.35)
                // Add a small pause between syllables
                try? await Task.sleep(nanoseconds: UInt64(delayBetween * 1_000_000_000))
            }
            
            // Call completion after all syllables are spoken
            completion?()
        }
    }
    
    // MARK: - Stop Speaking
    func stopSpeaking() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }
}

