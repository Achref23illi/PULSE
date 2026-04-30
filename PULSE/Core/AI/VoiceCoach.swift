//
//  VoiceCoach.swift
//  PULSE
//
//  Voice in (Speech framework) + voice out (AVSpeechSynthesizer).
//
//  STT: SFSpeechRecognizer with on-device recognition where supported.
//       Requires NSSpeechRecognitionUsageDescription in Info.
//  TTS: AVSpeechSynthesizer with the Enhanced en-US voice when available.
//
//  Exposes:
//   • startListening(onTranscript:) → AsyncStream<String>
//   • stopListening()
//   • speak(_ text: String)
//   • amplitude (0…1, observed mic level for the AI signature)
//

import AVFoundation
import Speech

@Observable
@MainActor
final class VoiceCoach: NSObject {

    // MARK: Public observable state

    /// 0…1 mic level. Drives `AISignature(amplitude:)` while listening.
    var amplitude: Double = 0
    var isListening: Bool = false
    var isSpeaking: Bool = false
    var transcript: String = ""

    // MARK: Engine

    private let audioEngine = AVAudioEngine()
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private let synth = AVSpeechSynthesizer()

    override init() {
        super.init()
        synth.delegate = self
    }

    // MARK: Permissions

    /// Requests speech-recognition + microphone authorization. Returns true
    /// only if both are granted.
    func requestPermissions() async -> Bool {
        let mic = await MicrophonePermission.request()
        let speech = await withCheckedContinuation { (cont: CheckedContinuation<SFSpeechRecognizerAuthorizationStatus, Never>) in
            SFSpeechRecognizer.requestAuthorization { cont.resume(returning: $0) }
        }
        return mic == .granted && speech == .authorized
    }

    // MARK: Listening

    /// Starts capturing audio and emits accumulating transcripts. Use
    /// `stopListening()` to finalize. Throws if audio session can't start
    /// or the recognizer is unavailable.
    func startListening() throws {
        guard !isListening else { return }
        guard let recognizer, recognizer.isAvailable else {
            throw NSError(domain: "VoiceCoach", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Speech recognizer unavailable"])
        }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement, options: [.duckOthers])
        try session.setActive(true, options: .notifyOthersOnDeactivation)

        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition {
            req.requiresOnDeviceRecognition = true
        }
        self.request = req

        let input = audioEngine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.request?.append(buffer)
            self?.updateAmplitude(from: buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        task = recognizer.recognitionTask(with: req) { [weak self] result, error in
            Task { @MainActor in
                guard let self else { return }
                if let result {
                    self.transcript = result.bestTranscription.formattedString
                }
                if error != nil || result?.isFinal == true {
                    self.cleanup()
                }
            }
        }

        isListening = true
        transcript = ""
    }

    func stopListening() {
        guard isListening else { return }
        request?.endAudio()
        task?.finish()
        cleanup()
    }

    private func cleanup() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request = nil
        task = nil
        isListening = false
        amplitude = 0
    }

    private func updateAmplitude(from buffer: AVAudioPCMBuffer) {
        guard let data = buffer.floatChannelData?[0] else { return }
        let length = Int(buffer.frameLength)
        var sum: Float = 0
        for i in 0..<length {
            sum += data[i] * data[i]
        }
        let rms = sqrt(sum / Float(length))
        let normalized = min(1, max(0, Double(rms) * 10))
        Task { @MainActor in
            // Smooth toward target so the bars don't jitter.
            self.amplitude = self.amplitude * 0.7 + normalized * 0.3
        }
    }

    // MARK: TTS

    func speak(_ text: String) {
        let utt = AVSpeechUtterance(string: text)
        utt.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95
        utt.pitchMultiplier = 1.0
        utt.voice = bestVoice()
        synth.speak(utt)
    }

    func stopSpeaking() {
        synth.stopSpeaking(at: .immediate)
    }

    private func bestVoice() -> AVSpeechSynthesisVoice? {
        let enhanced = AVSpeechSynthesisVoice.speechVoices()
            .first(where: { $0.language == "en-US" && $0.quality == .enhanced })
        return enhanced ?? AVSpeechSynthesisVoice(language: "en-US")
    }
}

extension VoiceCoach: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = true }
    }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = false }
    }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = false }
    }
}
