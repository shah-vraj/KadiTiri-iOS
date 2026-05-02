import Foundation

enum Rank: Int, CaseIterable {
    case two = 2
    case three = 3
    case four = 4
    case five = 5
    case six = 6
    case seven = 7
    case eight = 8
    case nine = 9
    case ten = 10
    case jack = 11
    case queen = 12
    case king = 13
    case ace = 14

    var shortName: String {
        switch self {
        case .two: return "2"
        case .three: return "3"
        case .four: return "4"
        case .five: return "5"
        case .six: return "6"
        case .seven: return "7"
        case .eight: return "8"
        case .nine: return "9"
        case .ten: return "10"
        case .jack: return "J"
        case .queen: return "Q"
        case .king: return "K"
        case .ace: return "A"
        }
    }

    var name: String {
        switch self {
        case .two: return "TWO"
        case .three: return "THREE"
        case .four: return "FOUR"
        case .five: return "FIVE"
        case .six: return "SIX"
        case .seven: return "SEVEN"
        case .eight: return "EIGHT"
        case .nine: return "NINE"
        case .ten: return "TEN"
        case .jack: return "JACK"
        case .queen: return "QUEEN"
        case .king: return "KING"
        case .ace: return "ACE"
        }
    }

    init?(name: String) {
        switch name.uppercased() {
        case "TWO": self = .two
        case "THREE": self = .three
        case "FOUR": self = .four
        case "FIVE": self = .five
        case "SIX": self = .six
        case "SEVEN": self = .seven
        case "EIGHT": self = .eight
        case "NINE": self = .nine
        case "TEN": self = .ten
        case "JACK": self = .jack
        case "QUEEN": self = .queen
        case "KING": self = .king
        case "ACE": self = .ace
        default: return nil
        }
    }
}

//MARK: -
//MARK: - Codable

extension Rank: Codable {
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(name)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let nameString = try container.decode(String.self)
        guard let rank = Rank(name: nameString) else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid Rank name: \(nameString)"
            )
        }
        self = rank
    }
}
