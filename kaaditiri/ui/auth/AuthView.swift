import SwiftUI

enum AppTextField: Hashable {
    case username, email, password
}

struct AuthView: View {

    @ObservedObject var viewModel: AuthViewModel

    var body: some View {
        ZStack {
            Color(.appPrimary).ignoresSafeArea()

            Group {
                if viewModel.isOnLoginScreen {
                    LoginView(viewModel: viewModel)
                        .transition(.opacity)
                } else {
                    SignupView(viewModel: viewModel)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.4), value: viewModel.isOnLoginScreen)
        }
        .onChange(of: viewModel.authState) { _, state in
            switch state {
            case .error(let message):
                viewModel.showToast(.message(message))
            default:
                break
            }
            viewModel.setAuthState(.idle)
        }
        .keyboardDismissToolbar()
        .dismissKeyboardOnTap()
    }
}

//#Preview {
//    AuthView(viewModel: Container.shared.authViewModel(), onLoginSuccess: {})
//}
