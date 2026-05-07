import SwiftUI

struct BaseConfirmationDialog: View {

    var title: String
    var message: String
    var subMessage: String
    var confirmButtonText: String = AppStrings.confirm
    var cancelButtonText: String = AppStrings.cancel
    var onConfirm: () -> Void
    var onCancel: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.75)
                .ignoresSafeArea()
                .onTapGesture { onCancel() }

            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.kadiTitleLarge)
                    .foregroundStyle(.appOnPrimary)
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 16)

                VStack(alignment: .leading, spacing: 10) {
                    if !message.isEmpty {
                        Text(message)
                            .font(.kadiBodyLarge)
                            .foregroundStyle(.appOnPrimary.opacity(0.8))
                    }
                    if !subMessage.isEmpty {
                        Text(subMessage)
                            .font(.kadiBodyLarge)
                            .foregroundStyle(.appOnPrimary.opacity(0.8))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)

                VStack(spacing: 8) {
                    BaseButton(
                        text: confirmButtonText,
                        onButtonClicked: onConfirm
                    )

                    BaseButton(
                        text: cancelButtonText,
                        backgroundColor: .appBackground,
                        textColor: .appOnBackground,
                        onButtonClicked: onCancel
                    )
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .background(.appPrimary)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 32)
        }
    }
}

extension View {
    func baseConfirmationDialog(
        data: Binding<AlertDialogData?>,
        onCancel: @escaping () -> Void = {}
    ) -> some View {
        ZStack {
            self
            if let dialogData = data.wrappedValue {
                BaseConfirmationDialog(
                    title: dialogData.title,
                    message: dialogData.message,
                    subMessage: dialogData.subMessage,
                    confirmButtonText: dialogData.confirmButtonText,
                    cancelButtonText: dialogData.cancelButtonText,
                    onConfirm: {
                        dialogData.onConfirmAction()
                        data.wrappedValue = nil
                    },
                    onCancel: {
                        data.wrappedValue = nil
                        onCancel()
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.95)))
                .animation(.easeInOut(duration: 0.2), value: data.wrappedValue != nil)
                .zIndex(1000)
            }
        }
    }
}

//#Preview {
//    BaseConfirmationDialog(
//        title: "Dialog title goes here",
//        message: "Dialog message will be shown here",
//        subMessage: "Dialog sub message will be shown here",
//        onConfirm: {},
//        onCancel: {}
//    )
//}
