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
    
    static func distributeCards(deck: [Card], participants: [String]) -> [String: [Card]] {
        var playerHands: [String: [Card]] = Dictionary(uniqueKeysWithValues: participants.map { ($0, []) })
        let cardsPerPlayer = deck.count / participants.count

        // Separate point-baseline cards from the power/batch pool
        let shuffledDeck = deck.shuffled()
        let pointCards = shuffledDeck.filter { $0.rank == .ten || $0.rank == .jack || $0.rank == .queen }
        let remainingCards = shuffledDeck.filter { $0.rank != .ten && $0.rank != .jack && $0.rank != .queen }

        var pointPool = pointCards
        var remainingPool = remainingCards
        var playerIndex = 0

        // Phase 1: Distribute Point Cards 1-by-1
        while !pointPool.isEmpty {
            let player = participants[playerIndex % participants.count]
            if (playerHands[player]?.count ?? 0) < cardsPerPlayer {
                playerHands[player]?.append(pointPool.removeFirst())
            }
            playerIndex += 1
            if playerHands.values.allSatisfy({ $0.count >= cardsPerPlayer }) { break }
        }

        // Phase 2: Distribute remaining cards in batches of 2
        while !remainingPool.isEmpty {
            let player = participants[playerIndex % participants.count]
            for _ in 0..<2 {
                if !remainingPool.isEmpty && (playerHands[player]?.count ?? 0) < cardsPerPlayer {
                    playerHands[player]?.append(remainingPool.removeFirst())
                }
            }
            playerIndex += 1
            if playerHands.values.allSatisfy({ $0.count >= cardsPerPlayer }) { break }
        }

        // Sort for UI and return
        return playerHands.mapValues { (hand: [Card]) in
            hand.sorted {
                if $0.suit != $1.suit { return $0.suit.order < $1.suit.order }
                return $0.rank.rawValue < $1.rank.rawValue
            }
        }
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
