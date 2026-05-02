import AVFoundation
import Foundation

struct VoiceInfo: Identifiable, Equatable {
    let id: String
    let name: String
    let languageCode: String
    let countryCode: String
}

final class TextToSpeechHelper: NSObject {

    // MARK: -
    // MARK: - Private variables

    private let synthesizer = AVSpeechSynthesizer()
    private var currentVoice: AVSpeechSynthesisVoice? = nil
    private var currentLanguageCode: String = "en"
    private var initListeners: [() -> Void] = []
    private var hasCalledListeners = false

    // MARK: -
    // MARK: - Initializer

    override init() {
        super.init()
        synthesizer.delegate = self
        configureAudioSession()
        fireInitListeners()
    }

    // MARK: -
    // MARK: - Public functions

    func addInitListener(_ listener: @escaping () -> Void) {
        if hasCalledListeners {
            listener()
        } else {
            initListeners.append(listener)
        }
    }

    func setLanguage(_ languageCode: String) {
        currentLanguageCode = languageCode
        currentVoice = nil
    }

    func getVoices(languageCode: String, countryCode: String = "") -> [VoiceInfo] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { voice in
                if languageCode.contains("-") {
                    return voice.language.hasPrefix(languageCode)
                }
                return voice.language.hasPrefix(languageCode + "-")
                    || voice.language == languageCode
            }
            .map { voice in
                let parts = voice.language.split(separator: "-")
                let langCode = parts.first.map(String.init) ?? languageCode
                let countryCode = parts.dropFirst().first.map(String.init) ?? ""
                return VoiceInfo(
                    id: voice.identifier,
                    name: voice.name,
                    languageCode: langCode,
                    countryCode: countryCode
                )
            }
            .sorted { $0.name < $1.name }
    }

    func setVoice(_ voice: VoiceInfo) {
        currentVoice = AVSpeechSynthesisVoice(identifier: voice.id)
    }

    func speak(_ communication: Communication) {
        speak(communication.message)
    }

    func speak(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        activateAudioSession()
        let utterance = AVSpeechUtterance(string: trimmed)
        if let voice = currentVoice {
            utterance.voice = voice
        } else {
            utterance.voice = defaultVoice(for: currentLanguageCode)
        }
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        utterance.volume = 1.0
        synthesizer.speak(utterance)
    }

    func release() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        deactivateAudioSession()
    }

    // MARK: -
    // MARK: - Private functions

    private func fireInitListeners() {
        guard !hasCalledListeners else { return }
        hasCalledListeners = true
        let listeners = initListeners
        initListeners.removeAll()
        listeners.forEach { $0() }
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .spokenAudio,
                options: [.duckOthers, .mixWithOthers]
            )
        } catch {
            print("[TextToSpeechHelper] Audio session config failed: \(error)")
        }
    }

    private func activateAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    private func deactivateAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func defaultVoice(for languageCode: String) -> AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice.speechVoices()
            .first { $0.language.hasPrefix(languageCode) }
            ?? AVSpeechSynthesisVoice(language: languageCode)
    }
}

// MARK: -
// MARK: - AVSpeechSynthesizerDelegate

extension TextToSpeechHelper: AVSpeechSynthesizerDelegate {

    func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance
    ) {
        deactivateAudioSession()
    }

    func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance
    ) {
        deactivateAudioSession()
    }
}
