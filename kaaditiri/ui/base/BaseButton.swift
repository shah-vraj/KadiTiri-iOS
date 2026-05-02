import SwiftUI

struct BaseButton: View {

    var text: String
    var backgroundColor: Color = .appSecondary
    var cornerRadius: CGFloat = 10
    var textColor: Color = .appOnSecondary
    var font: Font = .kadiLabelMedium
    var enabled: Bool = true
    var isLoading: Bool = false
    var onButtonClicked: () -> Void

    var body: some View {
        Button(action: { if enabled && !isLoading { onButtonClicked() } }) {
            ZStack {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(
                        enabled && !isLoading
                            ? backgroundColor
                            : backgroundColor.opacity(0.75)
                    )
                    .frame(height: 52)

                HStack(spacing: 8) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(textColor)
                            .frame(width: 24, height: 24)
                    }

                    Text(text)
                        .font(font)
                        .foregroundStyle(textColor)
                        .lineSpacing(4)
                }
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .disabled(!enabled || isLoading)
    }
}

//#Preview {
//    BaseButton(text: "Test Button") { }
//}
