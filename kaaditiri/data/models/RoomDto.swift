import Foundation

struct RoomDto: Codable {

    private static let createdAtOutputFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
    private static let createdAtInputFormatters: [ISO8601DateFormatter] = {
        let formatter = ISO8601DateFormatter()
        let fractionalSecondsFormatter = ISO8601DateFormatter()
        fractionalSecondsFormatter.formatOptions = [
            .withInternetDateTime, .withFractionalSeconds,
        ]
        return [fractionalSecondsFormatter, formatter]
    }()

    // MARK: -
    // MARK: - Public variables

    var host: String = ""
    var participants: [User] = []
    var state: String = RoomState.waiting.rawValue
    var trumpSuit: String? = nil
    var turn: String? = nil
    var playingCards: [String: [String]] = [:]
    var currentGame: [PlayedCardDto] = []
    var winningCards: [String: [String]] = [:]
    var currentBid: Int = 0
    var bidWinner: String? = nil
    var activeBidders: [String] = []
    var friendCards: [String] = []
    var friendCardOwners: [String: String] = [:]
    var friendCardPlayCount: [String: Int] = [:]
    var roundWinner: String? = nil
    var reshuffleVotes: [String: String] = [:]
    var currentCommunication: Communication? = nil
    var createdAt: String = RoomDto.currentTimestamp()

    // MARK: -
    // MARK: - Initializer

    init(
        host: String = "",
        participants: [User] = [],
        state: String = RoomState.waiting.rawValue,
        trumpSuit: String? = nil,
        turn: String? = nil,
        playingCards: [String: [String]] = [:],
        currentGame: [PlayedCardDto] = [],
        winningCards: [String: [String]] = [:],
        currentBid: Int = 0,
        bidWinner: String? = nil,
        activeBidders: [String] = [],
        friendCards: [String] = [],
        friendCardOwners: [String: String] = [:],
        friendCardPlayCount: [String: Int] = [:],
        roundWinner: String? = nil,
        reshuffleVotes: [String: String] = [:],
        currentCommunication: Communication? = nil,
        createdAt: String = RoomDto.currentTimestamp()
    ) {
        self.host = host
        self.participants = participants
        self.state = state
        self.trumpSuit = trumpSuit
        self.turn = turn
        self.playingCards = playingCards
        self.currentGame = currentGame
        self.winningCards = winningCards
        self.currentBid = currentBid
        self.bidWinner = bidWinner
        self.activeBidders = activeBidders
        self.friendCards = friendCards
        self.friendCardOwners = friendCardOwners
        self.friendCardPlayCount = friendCardPlayCount
        self.roundWinner = roundWinner
        self.reshuffleVotes = reshuffleVotes
        self.currentCommunication = currentCommunication
        self.createdAt = createdAt
    }

    // MARK: -
    // MARK: - Public functions

    func toUiState(roomCode: String) -> GameUiState {
        let totalPlayers = participants.count
        let canHaveEvenTeamSize = totalPlayers % 2 == 0

        let deckCount = DeckGenerator.numberOfDecks(for: totalPlayers)
        let totalPointsInGame = deckCount * DeckGenerator.totalPointsInOneDeck
        let rawThreshold = Double(totalPointsInGame) * 0.70
        let bonusFriendThreshold = Int((rawThreshold / 5.0).rounded(.up)) * 5

        let bidderTeamSize = totalPlayers / 2
        let bonusFriends: Int
        if canHaveEvenTeamSize {
            bonusFriends = 0
        } else if currentBid >= bonusFriendThreshold {
            bonusFriends = 1
        } else {
            bonusFriends = 0
        }

        let baseFriends = max(bidderTeamSize - 1, 0)
        let friendsCount = baseFriends + bonusFriends

        return GameUiState(
            roomCode: roomCode,
            host: host,
            participants: participants,
            state: state,
            trumpSuit: trumpSuit,
            turn: turn,
            playingCards: playingCards.mapValues { CardSerializer.fromJsonList($0) },
            currentGame: CardSerializer.fromJsonList(currentGame.map { $0.card }),
            currentGameWithPlayer: currentGame.compactMap { $0.toPlayedCard() },
            winningCards: winningCards.mapValues { CardSerializer.fromJsonList($0) },
            currentBid: currentBid,
            bidWinner: bidWinner,
            activeBidders: activeBidders,
            friendCards: friendCards,
            friendCardOwners: friendCardOwners,
            friendCardPlayCount: friendCardPlayCount,
            roundWinner: roundWinner,
            reshuffleVotes: reshuffleVotes,
            currentCommunication: currentCommunication,
            createdAt: createdAt,
            baseFriends: baseFriends,
            bonusFriendThreshold: bonusFriendThreshold,
            canHaveEvenTeamSize: canHaveEvenTeamSize,
            friendsCount: friendsCount
        )
    }
}

// MARK: -
// MARK: - RoomState

enum RoomState: String, Codable, CaseIterable {
    case notReady = "NOT_READY"
    case waiting = "WAITING"
    case bidding = "BIDDING"
    case voting = "VOTING"
    case trumpSelection = "TRUMP_SELECTION"
    case playing = "PLAYING"
    case result = "RESULT"
}

//MARK: -
//MARK: - Extension

extension RoomDto {
    
    enum Keys: String {
        case host
        case participants
        case state
        case trumpSuit
        case turn
        case playingCards
        case currentGame
        case winningCards
        case currentBid
        case bidWinner
        case activeBidders
        case friendCards
        case friendCardOwners
        case friendCardPlayCount
        case roundWinner
        case reshuffleVotes
        case currentCommunication
        case createdAt
    }

    init?(dict: [String: Any]) {
        self.host = dict["host"] as? String ?? ""
        self.state = dict["state"] as? String ?? RoomState.waiting.rawValue
        self.trumpSuit = dict["trumpSuit"] as? String
        self.turn = dict["turn"] as? String
        self.bidWinner = dict["bidWinner"] as? String
        self.roundWinner = dict["roundWinner"] as? String
        self.currentBid = dict["currentBid"] as? Int ?? 0
        self.participants = (dict["participants"] as? [[String: Any]] ?? []).compactMap {
            User(dict: $0)
        }
        self.activeBidders = dict["activeBidders"] as? [String] ?? []
        self.friendCards = dict["friendCards"] as? [String] ?? []
        self.friendCardOwners = dict["friendCardOwners"] as? [String: String] ?? [:]
        self.friendCardPlayCount = dict["friendCardPlayCount"] as? [String: Int] ?? [:]
        self.reshuffleVotes = dict["reshuffleVotes"] as? [String: String] ?? [:]
        self.playingCards = dict["playingCards"] as? [String: [String]] ?? [:]
        self.winningCards = dict["winningCards"] as? [String: [String]] ?? [:]
        self.currentGame = (dict["currentGame"] as? [[String: Any]] ?? []).compactMap {
            PlayedCardDto(dict: $0)
        }
        if let commDict = dict["currentCommunication"] as? [String: Any] {
            self.currentCommunication = Communication(dict: commDict)
        } else {
            self.currentCommunication = nil
        }
        self.createdAt = dict["createdAt"] as? String ?? RoomDto.currentTimestamp()
    }

    func toFirebaseDict() -> [String: Any] {
        var dict: [String: Any] = [
            "host": host,
            "participants": participants.map { $0.toFirebaseDict() },
            "state": state,
            "playingCards": playingCards,
            "currentGame": currentGame.map { $0.toFirebaseDict() },
            "winningCards": winningCards,
            "currentBid": currentBid,
            "activeBidders": activeBidders,
            "friendCards": friendCards,
            "friendCardOwners": friendCardOwners,
            "friendCardPlayCount": friendCardPlayCount,
            "reshuffleVotes": reshuffleVotes,
            "createdAt": createdAt,
        ]
        dict["trumpSuit"] = trumpSuit ?? NSNull()
        dict["turn"] = turn ?? NSNull()
        dict["bidWinner"] = bidWinner ?? NSNull()
        dict["roundWinner"] = roundWinner ?? NSNull()
        dict["currentCommunication"] = currentCommunication?.toFirebaseDict() ?? NSNull()
        return dict
    }

    static func currentTimestamp() -> String {
        createdAtOutputFormatter.string(from: Date())
    }

    static func parseCreatedAt(_ value: String) -> Date? {
        for formatter in createdAtInputFormatters {
            if let date = formatter.date(from: value) {
                return date
            }
        }
        return nil
    }
}
