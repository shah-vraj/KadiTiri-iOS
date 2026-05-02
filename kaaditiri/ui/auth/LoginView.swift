import SwiftUI

struct LoginView: View {

    @ObservedObject var viewModel: AuthViewModel
    @State private var isShowingForgotPasswordDialog = false
    @FocusState private var focusedField: AppTextField?

    private var isLoading: Bool {
        if case .loading = viewModel.authState { return true }
        return false
    }

    var body: some View {
        ZStack {
            VStack(spacing: 16) {
                Text(AppStrings.welcomeBack)
                    .font(.kadiTitleLarge)
                    .foregroundStyle(.appOnPrimary)

                BaseTextField(
                    text: $viewModel.loginEmail,
                    focusField: $focusedField,
                    focusedField: .email,
                    placeholder: AppStrings.emailField,
                    keyboardType: .emailAddress,
                    textInputAutoCapitalization: .never,
                    onSubmit: { focusedField = .password }
                )
                .padding(.top, 16)
                .disabled(isLoading)

                BaseTextField(
                    text: $viewModel.loginPassword,
                    focusField: $focusedField,
                    focusedField: .password,
                    placeholder: AppStrings.passwordField,
                    isPassword: true,
                    submitLabel: .done,
                    textInputAutoCapitalization: .never,
                    onSubmit: { focusedField = nil }
                )
                .disabled(isLoading)

                HStack {
                    Spacer()
                    Text(AppStrings.forgotPassword)
                        .font(.kadiBodyLarge)
                        .foregroundStyle(.appOnPrimary)
                        .onTapGesture {
                            guard !isLoading else { return }
                            if viewModel.validateEmail(viewModel.loginEmail) {
                                isShowingForgotPasswordDialog = true
                            }
                        }
                }
                .padding(.top, 10)

                BaseButton(
                    text: AppStrings.loginButton,
                    isLoading: isLoading,
                    onButtonClicked: { viewModel.onLoginClicked() }
                )
                .padding(.top, 24)

                Text(AppStrings.dontHaveAnAccountSignUp)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appOnPrimary)
                    .padding(.top, 24)
                    .onTapGesture {
                        guard !isLoading else { return }
                        viewModel.setIsOnLoginScreen(false)
                    }
            }
            .padding(16)
        }
        .handleAlertDialog(viewModel: viewModel)
        .onChange(of: isShowingForgotPasswordDialog) { _, showing in
            guard showing else { return }
            viewModel.showAlertDialog(
                AlertDialogData.make(
                    for: .forgotPassword(
                        email: viewModel.loginEmail,
                        onForgotPassword: {
                            viewModel.showAlertDialog(nil)
                            viewModel.sendPasswordResetMail(email: viewModel.loginEmail)
                        }
                    ))
            )
            isShowingForgotPasswordDialog = false
        }
    }
}

//#Preview {
//    LoginView(viewModel: Container.shared.authViewModel())
//}
