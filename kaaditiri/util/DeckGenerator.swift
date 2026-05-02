import Foundation

enum DeckGenerator {

    // MARK: -
    // MARK: - Public variables

    static let totalCardsInOneDeck = 52
    static let totalPointsInOneDeck = 250
    static let noOfPlayersPerDeck = 4

    // MARK: -
    // MARK: - Public functions

    static func generateDeck(playerCount: Int) -> [Card] {
        guard playerCount > 0 else { return [] }

        let deckCount = numberOfDecks(for: playerCount)
        var deck: [Card] = []

        for _ in 0..<deckCount {
            for suit in Suit.allCases {
                for rank in Rank.allCases {
                    deck.append(Card(suit: suit, rank: rank))
                }
            }
        }

        return thoroughShuffle(removeExtraCards(deck, playerCount: playerCount))
    }

    static func getInitialBid(playerCount: Int) -> Int {
        let bidThreshold: Double = (playerCount % 2 == 0) ? 0.6 : 0.5
        let deckCount = numberOfDecks(for: playerCount)
        let initialBid = Double(deckCount * totalPointsInOneDeck) * bidThreshold
        return Int((initialBid / 5.0).rounded(.up)) * 5
    }

    static func numberOfDecks(for playerCount: Int) -> Int {
        (playerCount + (noOfPlayersPerDeck - 1)) / noOfPlayersPerDeck
    }

    // MARK: -
    // MARK: - Private functions

    private static func thoroughShuffle(_ cards: [Card]) -> [Card] {
        var shuffled = cards.shuffled()

        for _ in 0..<3 {
            let midpoint = shuffled.count / 2
            let offset = Int.random(in: -5...5)
            let cutPoint = max(0, min(shuffled.count, midpoint + offset))

            let left = Array(shuffled[0..<cutPoint])
            let right = Array(shuffled[cutPoint...])

            var interleaved: [Card] = []
            interleaved.reserveCapacity(shuffled.count)
            let maxLen = max(left.count, right.count)
            for i in 0..<maxLen {
                if i < left.count { interleaved.append(left[i]) }
                if i < right.count { interleaved.append(right[i]) }
            }

            shuffled = interleaved.shuffled()
        }

        return shuffled
    }

    private static func removeExtraCards(_ cards: [Card], playerCount: Int) -> [Card] {
        let remainder = cards.count % playerCount
        guard remainder != 0 else { return cards }

        let sorted = cards.sorted { $0.rank.rawValue < $1.rank.rawValue }
        return Array(sorted.dropFirst(remainder))
    }
}
