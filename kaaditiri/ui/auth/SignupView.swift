import SwiftUI

struct SignupView: View {

    @ObservedObject var viewModel: AuthViewModel
    @FocusState private var focusedField: AppTextField?

    private var isLoading: Bool {
        if case .loading = viewModel.authState { return true }
        return false
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(AppStrings.createAnAccount)
                .font(.kadiTitleLarge)
                .foregroundStyle(.appOnPrimary)

            BaseTextField(
                text: $viewModel.signUpUsername,
                focusField: $focusedField,
                focusedField: .username,
                placeholder: AppStrings.usernameField,
                keyboardType: .default,
                onSubmit: { focusedField = .email }
            )
            .padding(.top, 16)
            .disabled(isLoading)

            BaseTextField(
                text: $viewModel.signUpEmail,
                focusField: $focusedField,
                focusedField: .email,
                placeholder: AppStrings.emailField,
                keyboardType: .emailAddress,
                textInputAutoCapitalization: .never,
                onSubmit: { focusedField = .password }
            )
            .disabled(isLoading)

            BaseTextField(
                text: $viewModel.signUpPassword,
                focusField: $focusedField,
                focusedField: .password,
                placeholder: AppStrings.passwordField,
                isPassword: true,
                submitLabel: .done,
                textInputAutoCapitalization: .never,
                onSubmit: { focusedField = nil }
            )
            .disabled(isLoading)

            BaseButton(
                text: AppStrings.signUpButton,
                isLoading: isLoading,
                onButtonClicked: { viewModel.onSignupClicked() }
            )
            .padding(.top, 24)

            Text(AppStrings.alreadyHaveAnAccountLogin)
                .font(.kadiBodyMedium)
                .foregroundStyle(.appOnPrimary)
                .padding(.top, 24)
                .onTapGesture {
                    guard !isLoading else { return }
                    viewModel.setIsOnLoginScreen(true)
                }
        }
        .padding(16)
    }
}

//#Preview {
//    SignupView(viewModel: Container.shared.authViewModel())
//}
