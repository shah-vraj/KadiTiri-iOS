import Combine
import Foundation

// MARK: -
// MARK: - AuthState

enum AuthState: Equatable {
    case idle
    case loading
    case error(message: String)
}

// MARK: -
// MARK: - AuthViewModel

@MainActor
final class AuthViewModel: BaseViewModel {

    private let authRepository: any AuthRepository

    @Published var isOnLoginScreen: Bool = false
    @Published var loginEmail: String = ""
    @Published var loginPassword: String = ""

    @Published var signUpUsername: String = ""
    @Published var signUpEmail: String = ""
    @Published var signUpPassword: String = ""

    @Published var authState: AuthState = .idle

    // MARK: -
    // MARK: - Initializer

    init(
        authRepository: any AuthRepository,
        settingsRepository: any SettingsRepository,
        textToSpeechHelper: TextToSpeechHelper
    ) {
        self.authRepository = authRepository
        super.init(settingsRepository: settingsRepository, textToSpeechHelper: textToSpeechHelper)
    }

    // MARK: -
    // MARK: - Public functions

    func setIsOnLoginScreen(_ isOnLoginScreen: Bool) {
        self.isOnLoginScreen = isOnLoginScreen
    }

    func onLoginEmailChange(_ email: String) {
        loginEmail = email
    }

    func onLoginPasswordChange(_ password: String) {
        loginPassword = password
    }

    func onSignUpUsernameChange(_ username: String) {
        if username.count <= 15 {
            signUpUsername = username
        }
    }

    func onSignUpEmailChange(_ email: String) {
        signUpEmail = email
    }

    func onSignUpPasswordChange(_ password: String) {
        signUpPassword = password
    }

    func onLoginClicked() {
        let email = loginEmail.trimmingCharacters(in: .whitespaces)
        let password = loginPassword.trimmingCharacters(in: .whitespaces)

        let (isValid, error) = areEmailAndPasswordValid(email: email, password: password)
        guard isValid else {
            if let error { showToast(.message(error)) }
            return
        }

        Task {
            setAuthState(.loading)
            do {
                for try await _ in authRepository.login(email: email, password: password) {
                    onLoginSuccess()
                }
            } catch {
                onAuthFailure(error)
            }
        }
    }

    func onSignupClicked() {
        let username = signUpUsername.trimmingCharacters(in: .whitespaces)
        let email = signUpEmail.trimmingCharacters(in: .whitespaces)
        let password = signUpPassword.trimmingCharacters(in: .whitespaces)

        guard !username.isEmpty else {
            showToast(.message(AppStrings.usernameEmpty))
            return
        }

        let (isValid, error) = areEmailAndPasswordValid(email: email, password: password)
        guard isValid else {
            if let error { showToast(.message(error)) }
            return
        }

        Task {
            setAuthState(.loading)
            do {
                for try await _ in authRepository.signup(
                    email: email,
                    password: password,
                    username: username
                ) {
                    onSignUpSuccess()
                }
            } catch {
                onAuthFailure(error)
            }
        }
    }

    @discardableResult
    func validateEmail(_ email: String) -> Bool {
        guard isEmailValid(email) else {
            showToast(.message(AppStrings.pleaseEnterValidEmail))
            return false
        }
        return true
    }

    func sendPasswordResetMail(email: String) {
        Task {
            do {
                for try await _ in authRepository.sendPasswordResetEmail(email: email) {}
            } catch {
                onFailure(error)
            }
            showToast(.message(AppStrings.passwordResetEmailSent))
        }
    }

    func setAuthState(_ state: AuthState) {
        authState = state
    }

    // MARK: -
    // MARK: - Private functions

    private func areEmailAndPasswordValid(
        email: String,
        password: String
    ) -> (isValid: Bool, errorKey: String?) {
        guard isEmailValid(email) else {
            return (false, AppStrings.emailNotValid)
        }
        guard password.count >= 6 else {
            return (false, AppStrings.passwordTooShort)
        }
        return (true, nil)
    }

    private func onLoginSuccess() {
        clearTextFieldValue()
        showToast(.message(AppStrings.loginSuccessful))
        setAuthState(.idle)
    }

    private func onSignUpSuccess() {
        clearTextFieldValue()
        showToast(.message(AppStrings.signupSuccessful))
        setAuthState(.idle)
    }
    
    private func clearTextFieldValue() {
        loginEmail = ""
        loginPassword = ""
        signUpUsername = ""
        signUpEmail = ""
        signUpPassword = ""
    }

    private func isEmailValid(_ email: String) -> Bool {
        guard !email.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        let predicate = NSPredicate(
            format: "SELF MATCHES %@",
            "[A-Z0-9a-z._%+\\-]+@[A-Za-z0-9.\\-]+\\.[A-Za-z]{2,}"
        )
        return predicate.evaluate(with: email)
    }

    private func onAuthFailure(_ error: Error) {
        setAuthState(.error(message: error.localizedDescription))
    }
}
