import SwiftUI

struct CommunicationOverlay: View {

    let isVisible: Bool
    let senderName: String
    let message: String

    private var truncatedName: String {
        senderName.count > 10
            ? String(senderName.prefix(7)) + "…"
            : senderName
    }

    private var attributedText: AttributedString {
        var result = AttributedString()
        var nameAttr = AttributedString("\(truncatedName): ")
        nameAttr.font = Font.kadiBodyMedium.bold()
        result += nameAttr
        var msgAttr = AttributedString(message)
        msgAttr.font = Font.kadiBodyMedium
        result += msgAttr
        return result
    }

    var body: some View {
        if isVisible {
            Text(attributedText)
                .foregroundStyle(Color.black)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(color: Color.black.opacity(0.22), radius: 12, x: 0, y: 6)
                .padding(.top, 60) // AdView height
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .transition(.move(edge: .top).combined(with: .opacity))
        }
    }
}
