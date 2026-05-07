import SwiftUI
import UIKit

// MARK: -
// MARK: - ToastHandler

struct ToastHandler: View {
    @ObservedObject var viewModel: BaseViewModel

    var body: some View {
        if let text = viewModel.toastMessage.displayText {
            ToastOverlay(message: text)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        viewModel.onToastMessageShown()
                    }
                }
        }
    }
}

// MARK: -
// MARK: - ToastOverlay

struct ToastOverlay: View {
    let message: String

    var body: some View {
        VStack {
            Spacer()
            Text(message)
                .font(.kadiBodyMedium)
                .foregroundStyle(.appPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 25)
                .padding(.vertical, 15)
                .background(.appOnPrimary)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 10)
                .padding(.horizontal, 32)
                .padding(.bottom, 100)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.easeInOut(duration: 1), value: message)
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

extension View {
    func handleToast(viewModel: BaseViewModel) -> some View {
        ZStack {
            self
            ToastHandler(viewModel: viewModel)
        }
    }
}

// MARK: -
// MARK: - AlertDialogHandler

struct AlertDialogHandler: View {
    @ObservedObject var viewModel: BaseViewModel

    var body: some View {
        if let data = viewModel.showAlertDialog {
            BaseConfirmationDialog(
                title: data.title,
                message: data.message,
                subMessage: data.subMessage,
                onConfirm: {
                    data.onConfirmAction()
                    viewModel.showAlertDialog(nil)
                },
                onCancel: {
                    viewModel.showAlertDialog(nil)
                }
            )
            .transition(.opacity.combined(with: .scale(scale: 0.95)))
            .animation(.easeInOut(duration: 0.2), value: viewModel.showAlertDialog != nil)
            .zIndex(1000)
        }
    }
}

extension View {
    func handleAlertDialog(viewModel: BaseViewModel) -> some View {
        ZStack {
            self
            AlertDialogHandler(viewModel: viewModel)
        }
    }

    func dismissKeyboardOnTap(enabled: Bool = true) -> some View {
        modifier(KeyboardDismissOnTapModifier(isEnabled: enabled))
    }

    func keyboardDismissToolbar(enabled: Bool = true) -> some View {
        modifier(KeyboardDismissToolbarModifier(isEnabled: enabled))
    }
}

private struct KeyboardDismissOnTapModifier: ViewModifier {
    let isEnabled: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if isEnabled {
            content
                .contentShape(Rectangle())
                .simultaneousGesture(
                    TapGesture()
                        .onEnded { dismissActiveKeyboard() }
                )
        } else {
            content
        }
    }
}

private struct KeyboardDismissToolbarModifier: ViewModifier {
    let isEnabled: Bool
    @EnvironmentObject private var keyboardObserver: KeyboardObserver

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if isEnabled && keyboardObserver.isVisible {
                    HStack {
                        Spacer()

                        Text(AppStrings.done)
                            .font(.kadiLabelMedium)
                            .foregroundStyle(.blue)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                            .onTapGesture { dismissActiveKeyboard() }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 16)
                    .background(.appBackground)
                }
            }
    }
}

func dismissActiveKeyboard() {
    UIApplication.shared.sendAction(
        #selector(UIResponder.resignFirstResponder),
        to: nil,
        from: nil,
        for: nil
    )
}

// MARK: -
// MARK: - AlertDialogData

extension AlertDialogData {

    static func make(for type: AlertDialogType) -> AlertDialogData {
        switch type {
        case .joinRoom(let roomCode, let onJoin):
            return AlertDialogData(
                title: AppStrings.joinRoomTitle,
                message: AppStrings.joinRoomMessage,
                subMessage: AppStrings.joinRoomSubMessage(roomCode),
                confirmButtonText: AppStrings.confirm,
                cancelButtonText: AppStrings.cancel,
                onConfirmAction: onJoin
            )

        case .logout(let onLogout):
            return AlertDialogData(
                title: AppStrings.logoutTitle,
                message: AppStrings.logoutMessage,
                subMessage: "",
                confirmButtonText: AppStrings.confirm,
                cancelButtonText: AppStrings.cancel,
                onConfirmAction: onLogout
            )

        case .forgotPassword(let email, let onForgotPassword):
            return AlertDialogData(
                title: AppStrings.forgotPassword,
                message: AppStrings.forgotPasswordDialogMessage,
                subMessage: email,
                confirmButtonText: AppStrings.confirm,
                cancelButtonText: AppStrings.cancel,
                onConfirmAction: onForgotPassword
            )

        case .deleteAccount(let email, let onDelete):
            return AlertDialogData(
                title: AppStrings.deleteAccountTitle,
                message: AppStrings.deleteAccountMessage,
                subMessage: email,
                confirmButtonText: AppStrings.confirm,
                cancelButtonText: AppStrings.cancel,
                onConfirmAction: onDelete
            )
        case .updateAvailable(let version, let onUpdate):
            return AlertDialogData(
                title: AppStrings.updateAvailable,
                message: AppStrings.updateAvailableMessage,
                subMessage: AppStrings.newVersionAvailable(version),
                confirmButtonText: AppStrings.updateNow,
                cancelButtonText: AppStrings.later,
                onConfirmAction: onUpdate
            )
        }
    }
}

// MARK: -
// MARK: - OnPrimarySolidButton

struct OnPrimarySolidButton: View {
    var text: String
    var enabled: Bool = true
    var isLoading: Bool = false
    var onButtonClicked: () -> Void

    var body: some View {
        BaseButton(
            text: text,
            backgroundColor: .appOnPrimary,
            textColor: .appPrimary,
            enabled: enabled,
            isLoading: isLoading,
            onButtonClicked: onButtonClicked
        )
    }
}

// MARK: -
// MARK: - OnPrimaryStrokeButton

struct OnPrimaryStrokeButton: View {
    var text: String
    var enabled: Bool = true
    var isLoading: Bool = false
    var onButtonClicked: () -> Void

    var body: some View {
        BaseButton(
            text: text,
            backgroundColor: .appPrimary,
            textColor: .appOnPrimary,
            enabled: enabled,
            isLoading: isLoading,
            onButtonClicked: onButtonClicked
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10).stroke(.appOnPrimary, lineWidth: 1)
        )
        .padding(1)
    }
}
