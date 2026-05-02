import Foundation

protocol GameRepository: AnyObject {

    // MARK: -
    // MARK: - Room lifecycle

    func createRoom(user: User) async throws -> String

    func joinRoom(roomCode: String, user: User) async throws

    func updateState(roomCode: String, state: String) async throws

    func updateParticipants(roomCode: String, participants: [User]) async throws

    func closeRoom(roomCode: String) async throws

    func leaveRoom(roomCode: String, userId: String) async throws

    // MARK: -
    // MARK: - Game setup

    func setTrumpSuit(roomCode: String, suit: Suit) async throws

    func updateTurn(roomCode: String, userId: String) async throws

    func setPlayerHands(roomCode: String, hands: [String: [Card]]) async throws

    // MARK: -
    // MARK: - Bidding

    func initializeBidding(
        roomCode: String,
        participants: [User],
        initialBid: Int
    ) async throws

    func placeBid(roomCode: String, userId: String, bidAmount: Int) async throws

    func passBid(roomCode: String, userId: String) async throws

    func setTrumpAndFriends(roomCode: String, suit: Suit, friends: [String])
        async throws

    // MARK: -
    // MARK: - Round management

    func setCurrentGameCards(roomCode: String, cards: [PlayedCardDto])
        async throws

    func setRoundWinner(roomCode: String, winnerId: String?) async throws

    func updateFriendCardTracking(
        roomCode: String,
        playCount: [String: Int],
        owners: [String: String]
    ) async throws

    func addWinningCards(roomCode: String, userId: String, cardsWon: [Card])
        async throws

    // MARK: -
    // MARK: - Voting

    func initializeVoting(roomCode: String) async throws

    func castReshuffleVote(roomCode: String, userId: String, vote: String)
        async throws

    // MARK: -
    // MARK: - Communication

    func sendCommunication(roomCode: String, communication: Communication?)
        async throws

    // MARK: -
    // MARK: - Real-time observers

    func observeRoom(roomCode: String) -> AsyncThrowingStream<RoomDto, Error>

    func observeAvailableRooms(
        userId: String,
        onChange: @escaping ([String: RoomDto]) -> Void
    )

    func observeJoinedRooms(
        userId: String,
        onChange: @escaping ([String: RoomDto]) -> Void
    )

    // MARK: -
    // MARK: - Listener cleanup

    func removeRoomListener()

    func removeAllListeners()
}
