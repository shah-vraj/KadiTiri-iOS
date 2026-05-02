import Combine
import Foundation

@MainActor
class BaseViewModel: ObservableObject {

    private let settingsRepository: any SettingsRepository
    let textToSpeechHelper: TextToSpeechHelper

    @Published var toastMessage: AppToast = .nothing
    @Published var showAlertDialog: AlertDialogData? = nil
    @Published var hasVoiceCommsEnabled: Bool = true
    @Published var voiceLanguage: String = "en"
    @Published var voiceName: String = ""
    @Published var availableVoices: [VoiceInfo] = []

    var cancellables = Set<AnyCancellable>()
    
    var languageCode: String {
        switch voiceLanguage {
        case "gu": return "gu"
        case "hi": return "hi"
        case "en-GB": return "en"
        default: return "en"
        }
    }
    var countryCode: String {
        switch voiceLanguage {
        case "gu": return "IN"
        case "hi": return "IN"
        case "en-GB": return "GB"
        default: return "US"
        }
    }

    // MARK: -
    // MARK: - Initializer

    init(settingsRepository: any SettingsRepository, textToSpeechHelper: TextToSpeechHelper) {
        self.settingsRepository = settingsRepository
        self.textToSpeechHelper = textToSpeechHelper

        Publishers.CombineLatest3(
            settingsRepository.hasVoiceCommsEnabled,
            settingsRepository.voiceLanguage,
            settingsRepository.voiceName
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] enabled, language, name in
            guard let self else { return }
            self.hasVoiceCommsEnabled = enabled
            self.voiceLanguage = language
            self.voiceName = name
        }
        .store(in: &cancellables)
    }

    // MARK: -
    // MARK: - Public functions

    func showToast(_ appToast: AppToast) {
        toastMessage = appToast
    }

    func onToastMessageShown() {
        toastMessage = .nothing
    }

    func showAlertDialog(_ alertDialogData: AlertDialogData?) {
        showAlertDialog = alertDialogData
    }

    func loadAvailableVoices() {
        availableVoices = textToSpeechHelper.getVoices(
            languageCode: languageCode,
            countryCode: countryCode
        )
    }

    func setVoiceFromName(_ voiceName: String) {
        if let voice = availableVoices.first(where: { $0.name == voiceName }) {
            textToSpeechHelper.setVoice(voice)
        }
    }

    func onFailure(_ error: Error) {
        showToast(.message(error.localizedDescription))
    }
}
