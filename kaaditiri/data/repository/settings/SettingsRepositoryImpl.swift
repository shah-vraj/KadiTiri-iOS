import Combine
import Foundation

final class SettingsRepositoryImpl: SettingsRepository {

    // MARK: -
    // MARK: - PreferenceKeys

    private enum PreferenceKeys: String {
        case hasCompletedOnboarding = "has_completed_onboarding"
        case hasVoiceCommsEnabled = "has_voice_comms_enabled"
        case voiceLanguage = "voice_language"
        case voiceName = "voice_name"
    }

    // MARK: -
    // MARK: - Private variables

    private let defaults: UserDefaults
    private let _hasCompletedOnboarding: CurrentValueSubject<Bool, Never>
    private let _hasVoiceCommsEnabled: CurrentValueSubject<Bool, Never>
    private let _voiceLanguage: CurrentValueSubject<String, Never>
    private let _voiceName: CurrentValueSubject<String, Never>

    // MARK: -
    // MARK: - Initializer

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        _hasCompletedOnboarding = CurrentValueSubject(
            defaults.object(
                forKey: PreferenceKeys.hasCompletedOnboarding.rawValue
            ) as? Bool ?? false
        )
        _hasVoiceCommsEnabled = CurrentValueSubject(
            defaults.object(
                forKey: PreferenceKeys.hasVoiceCommsEnabled.rawValue
            ) as? Bool ?? true
        )
        _voiceLanguage = CurrentValueSubject(
            defaults.string(forKey: PreferenceKeys.voiceLanguage.rawValue)
                ?? "en"
        )
        _voiceName = CurrentValueSubject(
            defaults.string(forKey: PreferenceKeys.voiceName.rawValue) ?? ""
        )
    }

    // MARK: -
    // MARK: - Public variables

    var hasCompletedOnboarding: AnyPublisher<Bool, Never> {
        _hasCompletedOnboarding.eraseToAnyPublisher()
    }

    var hasVoiceCommsEnabled: AnyPublisher<Bool, Never> {
        _hasVoiceCommsEnabled.eraseToAnyPublisher()
    }

    var voiceLanguage: AnyPublisher<String, Never> {
        _voiceLanguage.eraseToAnyPublisher()
    }

    var voiceName: AnyPublisher<String, Never> {
        _voiceName.eraseToAnyPublisher()
    }

    // MARK: -
    // MARK: - Public functions

    func setOnboardingCompleted(_ completed: Bool) {
        defaults.set(
            completed,
            forKey: PreferenceKeys.hasCompletedOnboarding.rawValue
        )
        _hasCompletedOnboarding.send(completed)
    }

    func setVoiceCommsEnabled(_ enabled: Bool) {
        defaults.set(
            enabled,
            forKey: PreferenceKeys.hasVoiceCommsEnabled.rawValue
        )
        _hasVoiceCommsEnabled.send(enabled)
    }

    func setVoiceLanguage(_ language: String) {
        defaults.set(language, forKey: PreferenceKeys.voiceLanguage.rawValue)
        _voiceLanguage.send(language)
    }

    func setVoiceName(_ name: String) {
        defaults.set(name, forKey: PreferenceKeys.voiceName.rawValue)
        _voiceName.send(name)
    }
}
