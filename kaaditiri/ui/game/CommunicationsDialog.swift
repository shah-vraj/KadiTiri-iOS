import SwiftUI

struct CommunicationsDialog: View {

    var messages: [String]
    var onDismiss: () -> Void
    var onMessageSelected: (String) -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.75)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(alignment: .leading, spacing: 0) {
                Text(AppStrings.sendAMessage)
                    .font(.kadiTitleLarge)
                    .foregroundStyle(.appOnPrimary)
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 16)

                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(messages.enumerated()), id: \.offset) { index, message in
                            VStack(spacing: 0) {
                                Text(message)
                                    .font(.kadiLabelMedium)
                                    .foregroundStyle(.appOnPrimary)
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .contentShape(Rectangle())
                                    .onTapGesture { onMessageSelected(message) }

                                if index != messages.count - 1 {
                                    Color.appOnPrimary.opacity(0.1)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 1)
                                }
                            }
                        }
                    }
                    .id(UUID())
                    .padding(.horizontal, 24)
                }
                .frame(maxHeight: 300)

                HStack {
                    Spacer()
                    Text(AppStrings.cancel)
                        .font(.kadiLabelMedium)
                        .foregroundStyle(.appOnPrimary)
                        .padding(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8).stroke(.appOnPrimary, lineWidth: 1)
                        )
                        .onTapGesture { onDismiss() }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
            }
            .background(.appPrimary)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 32)
        }
    }
}
