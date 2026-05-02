import SwiftUI

struct HomeFloatingActionButton: View {

    var isFloatingButtonExtended: Bool
    var isProcessing: Bool = false
    var onClickExpandedFloatingButton: () -> Void

    var body: some View {
        Button(action: { onClickExpandedFloatingButton() }) {
            HStack(spacing: 10) {
                if isProcessing {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.appPrimary)
                        .frame(width: 20, height: 20)
                } else {
                    Text(AppStrings.plus)
                        .font(.kadiTitleLarge)
                        .fontWeight(.bold)
                        .foregroundStyle(.appPrimary)
                }

                if isFloatingButtonExtended {
                    Text(AppStrings.newRoom)
                        .font(.kadiLabelMedium)
                        .foregroundStyle(.appPrimary)
                        .transition(.opacity.combined(with: .move(edge: .trailing)))
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 15)
            .background(
                isProcessing
                    ? .appOnPrimary.opacity(0.75)
                    : .appOnPrimary
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.25), radius: 12, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .disabled(isProcessing)
        .animation(.easeInOut(duration: 0.3), value: isFloatingButtonExtended)
        .animation(.easeInOut(duration: 0.2), value: isProcessing)
    }
}

//#Preview {
//    HomeFloatingActionButton(isFloatingButtonExtended: true, isProcessing: false) { }
//}
