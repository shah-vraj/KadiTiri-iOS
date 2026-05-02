import Combine

protocol SettingsRepository: AnyObject {

    //MARK: -
    //MARK: - Read properties

    var hasCompletedOnboarding: AnyPublisher<Bool, Never> { get }

    var hasVoiceCommsEnabled: AnyPublisher<Bool, Never> { get }

    var voiceLanguage: AnyPublisher<String, Never> { get }

    var voiceName: AnyPublisher<String, Never> { get }

    //MARK: -
    //MARK: - Write operations

    func setOnboardingCompleted(_ completed: Bool)

    func setVoiceCommsEnabled(_ enabled: Bool)

    func setVoiceLanguage(_ language: String)

    func setVoiceName(_ name: String)
}
