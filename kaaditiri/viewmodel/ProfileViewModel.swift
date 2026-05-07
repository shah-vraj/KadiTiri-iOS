import Combine
import Foundation

@MainActor
final class ProfileViewModel: BaseViewModel {

    private let authRepository: any AuthRepository
    private let gameRepository: any GameRepository
    private let settingsRepository: any SettingsRepository

    @Published var uiState: ProfileUiState = ProfileUiState()
    @Published var isImagePickerShown: Bool = false
    @Published var hasUserDataChanged: Bool = false

    private var userData = User()
    private var voiceChangeTask: Task<Void, Never>? = nil

    // MARK: -
    // MARK: - Initializer

    init(
        authRepository: any AuthRepository,
        gameRepository: any GameRepository,
        settingsRepository: any SettingsRepository,
        textToSpeechHelper: TextToSpeechHelper
    ) {
        self.authRepository = authRepository
        self.gameRepository = gameRepository
        self.settingsRepository = settingsRepository
        super.init(settingsRepository: settingsRepository, textToSpeechHelper: textToSpeechHelper)
    }

    func loadCurrentUser() {
        Task {
            startLoading()
            if let email = authRepository.getCurrentUserEmail() {
                uiState.email = email
            }
            do {
                for try await user in authRepository.getUserData() {
                    onLoadCurrentUserSuccess(user)
                }
            } catch {
                onLoadCurrentUserFailure(error)
            }
        }
    }

    func onUsernameChange(_ username: String) {
        guard username.count <= 16 else { return }
        uiState.username = username
        hasUserDataChanged = userData.username != username
    }

    func onUserImageChange(_ imageIndex: Int) {
        uiState.selectedImage = imageIndex
        hasUserDataChanged = userData.profilePicture != imageIndex
    }

    func onImagePickerShown(_ show: Bool) {
        isImagePickerShown = show
    }

    func sendPasswordReset() {
        Task {
            startLoading()
            guard let email = authRepository.getCurrentUserEmail() else {
                stopLoading()
                return
            }
            do {
                for try await _ in authRepository.sendPasswordResetEmail(email: email) {}
            } catch {
                onFailure(error)
            }
            stopLoading()
            showToast(.message(AppStrings.passwordResetEmailSent))
        }
    }

    func saveProfile() {
        uiState.username = uiState.username.trimmingCharacters(in: .whitespaces)
        guard !uiState.username.isEmpty else {
            showToast(.message(AppStrings.errorCreateRoom))
            return
        }

        Task {
            startLoading()
            let userId = userData.userId
            guard !userId.isEmpty else {
                stopLoading()
                return
            }

            let user = User(
                userId: userId,
                username: uiState.username,
                profilePicture: uiState.selectedImage
            )

            do {
                for try await _ in authRepository.updateUserData(userId: userId, user: user) {}
            } catch {
                onFailure(error)
            }

            stopLoading()
            hasUserDataChanged = false
            userData = user
        }
    }

    func setVoiceCommsEnabled(_ enabled: Bool) {
        settingsRepository.setVoiceCommsEnabled(enabled)
    }

    func setVoiceLanguage(_ languageCode: String) {
        Task {
            settingsRepository.setVoiceLanguage(languageCode)
            textToSpeechHelper.setLanguage(languageCode)
            settingsRepository.setVoiceName(getDefaultVoiceName(for: languageCode))
//            try? await Task.sleep(for: .milliseconds(250))
//            loadAvailableVoices()
//            if let first = availableVoices.first {
//                setVoice(first)
//            }
        }
    }

    func setVoice(_ voice: VoiceInfo) {
        voiceChangeTask?.cancel()
        voiceChangeTask = Task {
            settingsRepository.setVoiceName(voice.name)
            textToSpeechHelper.setVoice(voice)
        }
    }

    func setVoiceAndPlayTestMessage(voice: VoiceInfo, message: String) {
        voiceChangeTask?.cancel()
        voiceChangeTask = Task {
            settingsRepository.setVoiceName(voice.name)
            textToSpeechHelper.setVoice(voice)
            try? await Task.sleep(for: .milliseconds(500))
            textToSpeechHelper.speak(message)
        }
    }

    func logout() {
        authRepository.logout()
        authRepository.removeAllListeners(userId: userData.userId)
        gameRepository.removeAllListeners()
    }

    func deleteAccount(onSuccess: @escaping () -> Void) {
        Task {
            startLoading()
            do {
                for try await _ in authRepository.deleteAccount() {}
                gameRepository.removeAllListeners()
                stopLoading()
                onSuccess()
            } catch {
                onFailure(error)
                stopLoading()
            }
        }
    }

    // MARK: -
    // MARK: - Private functions

    private func onLoadCurrentUserSuccess(_ user: User) {
        userData = user
        uiState.username = user.username
        uiState.selectedImage = user.profilePicture
        uiState.isLoading = false
    }

    private func startLoading() {
        guard !uiState.isLoading else { return }
        uiState.isLoading = true
    }

    private func stopLoading() {
        guard uiState.isLoading else { return }
        uiState.isLoading = false
    }

    private func onLoadCurrentUserFailure(_ error: Error) {
        showToast(.message(error.localizedDescription))
        uiState.isLoading = false
    }
    
    /// Delete later after new communication method
    private func getDefaultVoiceName(for languageCode: String) -> String {
        switch languageCode {
        case "gu": return "gu-IN-language"
        case "hi": return "hi-IN-language"
        case "en-GB": return "en-GB-language"
        default: return "en-US-language"
        }
    }
}
