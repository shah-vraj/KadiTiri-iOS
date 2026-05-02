import Foundation

struct GameUiState {

    // MARK: -
    // MARK: - Public variables

    var roomCode: String = ""
    var host: String = ""
    var participants: [User] = []
    var state: String = RoomState.notReady.rawValue
    var trumpSuit: String? = nil
    var turn: String? = nil
    var playingCards: [String: [Card]] = [:]
    var currentGame: [Card] = []
    var currentGameWithPlayer: [(String, Card)] = []
    var winningCards: [String: [Card]] = [:]
    var currentBid: Int = 0
    var bidWinner: String? = nil
    var activeBidders: [String] = []
    var friendCards: [String] = []
    var friendCardOwners: [String: String] = [:]
    var friendCardPlayCount: [String: Int] = [:]
    var roundWinner: String? = nil
    var reshuffleVotes: [String: String] = [:]
    var currentCommunication: Communication? = nil
    var createdAt: String = ISO8601DateFormatter().string(
        from: Calendar.current.date(
            byAdding: .day,
            value: -20,
            to: Date()
        ) ?? Date()
    )
    var baseFriends: Int = 0
    var bonusFriendThreshold: Int = 0
    var canHaveEvenTeamSize: Bool = true
    var friendsCount: Int = 0
    var isProcessing: Bool = false

    var roomStateForJoinedRoom: String {
        switch state {
        case RoomState.waiting.rawValue: return "Waiting for players"
        case RoomState.bidding.rawValue: return "Bidding"
        case RoomState.voting.rawValue: return "Voting"
        case RoomState.trumpSelection.rawValue: return "Trump Selection"
        case RoomState.playing.rawValue: return "Playing"
        case RoomState.result.rawValue: return "Results"
        default: return "Unknown"
        }
    }

    var bidderTeamMembers: [String] {
        guard let winner = bidWinner else { return [] }
        return [winner] + Array(friendCardOwners.values)
    }

    var scores: [String: Int] {
        winningCards.mapValues { cards in
            cards.reduce(0) { $0 + $1.points }
        }
    }

    static let bidderTeam = "Bidder Team"
    static let nonBidderTeam = "Non-Bidder Team"

    // MARK: -
    // MARK: - Initializer

    init(
        roomCode: String = "",
        host: String = "",
        participants: [User] = [],
        state: String = RoomState.notReady.rawValue,
        trumpSuit: String? = nil,
        turn: String? = nil,
        playingCards: [String: [Card]] = [:],
        currentGame: [Card] = [],
        currentGameWithPlayer: [(String, Card)] = [],
        winningCards: [String: [Card]] = [:],
        currentBid: Int = 0,
        bidWinner: String? = nil,
        activeBidders: [String] = [],
        friendCards: [String] = [],
        friendCardOwners: [String: String] = [:],
        friendCardPlayCount: [String: Int] = [:],
        roundWinner: String? = nil,
        reshuffleVotes: [String: String] = [:],
        currentCommunication: Communication? = nil,
        createdAt: String = ISO8601DateFormatter().string(from: Date()),
        baseFriends: Int = 0,
        bonusFriendThreshold: Int = 0,
        canHaveEvenTeamSize: Bool = true,
        friendsCount: Int = 0,
        isProcessing: Bool = false
    ) {
        self.roomCode = roomCode
        self.host = host
        self.participants = participants
        self.state = state
        self.trumpSuit = trumpSuit
        self.turn = turn
        self.playingCards = playingCards
        self.currentGame = currentGame
        self.currentGameWithPlayer = currentGameWithPlayer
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
        self.baseFriends = baseFriends
        self.bonusFriendThreshold = bonusFriendThreshold
        self.canHaveEvenTeamSize = canHaveEvenTeamSize
        self.friendsCount = friendsCount
        self.isProcessing = isProcessing
    }

    // MARK: -
    // MARK: - Public functions

    func getBidWinnerName() -> String {
        participants.first { $0.userId == bidWinner }?.username ?? "None"
    }

    func getHostname() -> String {
        getUsernameFromId(host)
    }

    func getRoundWinnerName() -> String {
        getUsernameFromId(roundWinner ?? "")
    }

    func getPlayerTurnName() -> String {
        getUsernameFromId(turn ?? "")
    }

    func getBiddingTeamPlayers() -> [PlayerDetails] {
        participants
            .filter { bidderTeamMembers.contains($0.userId) }
            .map { toPlayerDetail($0) }
    }

    func getNonBiddingTeamPlayers() -> [PlayerDetails] {
        participants
            .filter { !bidderTeamMembers.contains($0.userId) }
            .map { toPlayerDetail($0) }
    }

    func getUsernameFromId(_ userId: String) -> String {
        participants.first { $0.userId == userId }?.username ?? "Unknown"
    }

    // MARK: -
    // MARK: - Private functions

    private func toPlayerDetail(_ user: User) -> PlayerDetails {
        PlayerDetails(
            user: user,
            score: scores[user.userId] ?? 0,
            cards: winningCards[user.userId] ?? []
        )
    }

}
