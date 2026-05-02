import SwiftUI

// MARK: -
// MARK: - Theme

struct AppTheme: ViewModifier {
    func body(content: Content) -> some View {
        content
            .preferredColorScheme(.dark)
    }
}

extension View {
    func appTheme() -> some View {
        modifier(AppTheme())
    }
}

// MARK: -
// MARK: - Font Extension

extension Font {
    
    static let kadiDisplay = Font.poppins(.bold, size: 36)
    static let kadiHeadlineLarge = Font.poppins(.bold, size: 28)
    static let kadiHeadlineMedium = Font.poppins(.bold, size: 26)
    static let kadiHeadlineSmall = Font.poppins(.bold, size: 24)
    static let kadiTitleLarge = Font.poppins(.semibold, size: 24)
    static let kadiTitleMedium = Font.poppins(.semibold, size: 18)
    static let kadiTitleSmall = Font.poppins(.semibold, size: 16)
    static let kadiBodyLarge = Font.poppins(.medium, size: 16)
    static let kadiBodyMedium = Font.poppins(.medium, size: 14)
    static let kadiBodySmall = Font.poppins(.medium, size: 12)
    static let kadiLabelLarge = Font.poppins(.regular, size: 16)
    static let kadiLabelMedium = Font.poppins(.regular, size: 14)
    static let kadiLabelSmall = Font.poppins(.regular, size: 12)
    
    static func poppins(_ weight: Font.Weight = .regular, size: CGFloat) -> Font {
        let name: String
        switch weight {
        case .bold: name = "Poppins-Bold"
        case .semibold: name = "Poppins-SemiBold"
        case .medium: name = "Poppins-Medium"
        default: name = "Poppins-Regular"
        }
        return .custom(name, size: size)
    }
}
