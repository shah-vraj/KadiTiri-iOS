import Foundation

enum AppToast: Equatable {
    case message(String)
    case nothing
}

// MARK: -
// MARK: - Extension

extension AppToast {
    
    var displayText: String? {
        switch self {
        case .message(let text):
            return text
        case .nothing:
            return nil
        }
    }
}
