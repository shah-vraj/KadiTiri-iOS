import SwiftUI

enum Suit: String, CaseIterable, Codable {
    case hearts = "HEARTS"
    case diamonds = "DIAMONDS"
    case clubs = "CLUBS"
    case spades = "SPADES"

    // MARK: -
    // MARK: - Public variables

    var symbol: String {
        switch self {
        case .hearts: return "♥"
        case .diamonds: return "♦"
        case .clubs: return "♣"
        case .spades: return "♠"
        }
    }

    var color: Color {
        switch self {
        case .hearts, .diamonds: return .redSuit
        case .clubs, .spades: return .blackSuit
        }
    }
    
    var order: Int {
        switch self {
        case .hearts: return 0
        case .diamonds: return 1
        case .clubs: return 2
        case .spades: return 3
        }
    }

    var name: String { rawValue }

    // MARK: -
    // MARK: - Initializer

    init?(name: String) {
        self.init(rawValue: name.uppercased())
    }

    static func getSuit(from text: String) -> Suit {
        switch text {
        case "♥": return .hearts
        case "♦": return .diamonds
        case "♣": return .clubs
        case "♠": return .spades
        default: return .hearts
        }
    }
}
