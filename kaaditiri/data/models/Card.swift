import Foundation

struct Card {

    // MARK: -
    // MARK: - Public variables

    let suit: Suit
    let rank: Rank
    let uniqueId: String

    var points: Int {
        if suit == .spades && rank == .three { return 30 }
        if rank == .five { return 5 }
        if [Rank.ten, .jack, .queen, .king, .ace].contains(rank) { return 10 }
        return 0
    }

    var description: String { "\(rank.name) of \(suit.name)" }

    // MARK: -
    // MARK: - Initializer

    init(suit: Suit, rank: Rank, uniqueId: String = UUID().uuidString) {
        self.suit = suit
        self.rank = rank
        self.uniqueId = uniqueId
    }
}

//MARK: -
//MARK: - Identifiable

extension Card: Identifiable {
    var id: String { uniqueId }
}

// MARK: -
// MARK: - Codable

extension Card: Codable {
    enum CodingKeys: String, CodingKey {
        case suit
        case rank
        case uniqueId
    }
}

// MARK: -
// MARK: - Hashable

extension Card: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(uniqueId)
    }

    static func == (lhs: Card, rhs: Card) -> Bool {
        lhs.uniqueId == rhs.uniqueId
    }
}
