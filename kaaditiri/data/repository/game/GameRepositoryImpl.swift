import FirebaseDatabase
import Foundation

final class GameRepositoryImpl: GameRepository {

    // MARK: -
    // MARK: - Private variables

    private let roomsRef: DatabaseReference
    private var currentRoomCode: String? = nil
    private var roomObserverHandle: DatabaseHandle? = nil
    private var availableRoomsHandle: DatabaseHandle? = nil
    private var joinedRoomsHandle: DatabaseHandle? = nil

    // MARK: -
    // MARK: - Initializer

    init(database: DatabaseReference) {
        self.roomsRef = database.child("rooms")
    }

    // MARK: -
    // MARK: - Override functions

    func createRoom(user: User) async throws -> String {
        let roomCode = generateRoomCode()
        let roomDto = RoomDto(host: user.userId, participants: [user])
        try await roomsRef.child(roomCode).setValue(roomDto.toFirebaseDict())
        return roomCode
    }

    func joinRoom(roomCode: String, user: User) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).runFirebaseTransaction {
            currentData in
            guard let dict = currentData.value as? [String: Any], var room = RoomDto(dict: dict)
            else { return TransactionResult.abort() }

            // Already a participant → no-op
            if room.participants.contains(where: { $0.userId == user.userId }) {
                return TransactionResult.success(withValue: currentData)
            }
            // Only joinable when WAITING
            guard room.state == RoomState.waiting.rawValue else {
                return TransactionResult.abort()
            }

            room.participants = room.participants + [user]
            currentData.value = room.toFirebaseDict()
            return TransactionResult.success(withValue: currentData)
        }
    }

    func updateState(roomCode: String, state: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child(RoomDto.Keys.state.rawValue).setValue(state)
    }

    func updateParticipants(roomCode: String, participants: [User]) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child(RoomDto.Keys.participants.rawValue)
            .setValue(participants.map { $0.toFirebaseDict() })
    }

    func setTrumpSuit(roomCode: String, suit: Suit) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child(RoomDto.Keys.trumpSuit.rawValue).setValue(
            suit.rawValue
        )
    }

    func updateTurn(roomCode: String, userId: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child(RoomDto.Keys.turn.rawValue).setValue(userId)
    }

    func setPlayerHands(roomCode: String, hands: [String: [Card]]) async throws {
        guard !roomCode.isEmpty else { return }
        let serialized = hands.mapValues { CardSerializer.toJsonList($0) }
        try await roomsRef.child(roomCode).child(RoomDto.Keys.playingCards.rawValue).setValue(
            serialized
        )
    }

    func setCurrentGameCards(roomCode: String, cards: [PlayedCardDto])
        async throws
    {
        guard !roomCode.isEmpty else { return }
        let serialized = cards.map { $0.toFirebaseDict() }
        try await roomsRef.child(roomCode).child(RoomDto.Keys.currentGame.rawValue).setValue(
            serialized
        )
    }

    func addWinningCards(roomCode: String, userId: String, cardsWon: [Card]) async throws {
        guard !roomCode.isEmpty, !userId.isEmpty else { return }
        let serializedCards = CardSerializer.toJsonList(cardsWon)
        try await roomsRef.child(roomCode).child(RoomDto.Keys.winningCards.rawValue)
            .runFirebaseTransaction {
                currentData in
                var winningCards = currentData.value as? [String: Any] ?? [:]
                let existing = Self.stringList(from: winningCards[userId])
                winningCards[userId] = existing + serializedCards
                currentData.value = winningCards
                return TransactionResult.success(withValue: currentData)
            }
    }

    func closeRoom(roomCode: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).removeValue()
    }

    func leaveRoom(roomCode: String, userId: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).runFirebaseTransaction {
            currentData in
            guard let dict = currentData.value as? [String: Any], var room = RoomDto(dict: dict)
            else { return TransactionResult.success(withValue: currentData) }

            if room.host == userId {
                currentData.value = NSNull()
            } else {
                let filtered = room.participants.filter { $0.userId != userId }
                room.participants = filtered
                currentData.value = room.toFirebaseDict()
            }
            return TransactionResult.success(withValue: currentData)
        }
    }

    func observeRoom(roomCode: String) -> AsyncThrowingStream<RoomDto, Error> {
        AsyncThrowingStream { continuation in
            guard !roomCode.isEmpty else {
                continuation.finish(
                    throwing: NSError(
                        domain: "GameRepository",
                        code: -1,
                        userInfo: [
                            NSLocalizedDescriptionKey: "Invalid room code"
                        ]
                    )
                )
                return
            }

            let handle = roomsRef.child(roomCode).observe(.value) { snapshot in
                guard snapshot.exists(),
                    let dict = snapshot.value as? [String: Any]
                else {
                    continuation.finish(
                        throwing: NSError(
                            domain: "GameRepository",
                            code: -2,
                            userInfo: [
                                NSLocalizedDescriptionKey:
                                    "Room has been closed"
                            ]
                        )
                    )
                    return
                }
                if let room = RoomDto(dict: dict) {
                    continuation.yield(room)
                }
            } withCancel: { error in
                continuation.finish(throwing: error)
            }

            self.currentRoomCode = roomCode
            self.roomObserverHandle = handle

            continuation.onTermination = { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.roomsRef.child(roomCode).removeObserver(
                        withHandle: handle
                    )
                    if self.roomObserverHandle == handle {
                        self.roomObserverHandle = nil
                        self.currentRoomCode = nil
                    }
                }
            }
        }
    }

    func observeAvailableRooms(userId: String, onChange: @escaping ([String: RoomDto]) -> Void) {
        let query =
            roomsRef
            .queryOrdered(byChild: RoomDto.Keys.state.rawValue)
            .queryEqual(toValue: RoomState.waiting.rawValue)

        let handle = query.observe(.value) { [weak self] snapshot in
            guard self != nil else { return }
            let threshold =
                Calendar.current.date(byAdding: .day, value: -1, to: Date())
                ?? Date()
            var result: [String: RoomDto] = [:]

            for child in snapshot.children.allObjects as? [DataSnapshot] ?? [] {
                guard let roomCode = child.key as String?,
                    let dict = child.value as? [String: Any],
                    let room = RoomDto(dict: dict)
                else { continue }

                // Skip if user already joined
                if room.participants.contains(where: { $0.userId == userId }) {
                    continue
                }

                guard let createdAt = RoomDto.parseCreatedAt(room.createdAt) else {
                    continue
                }

                // Skip if room is older than 24 hours.
                if createdAt < threshold {
                    continue
                }

                result[roomCode] = room
            }
            onChange(result)
        }
        availableRoomsHandle = handle
    }

    func observeJoinedRooms(userId: String, onChange: @escaping ([String: RoomDto]) -> Void) {
        let handle = roomsRef.observe(.value) { snapshot in
            var result: [String: RoomDto] = [:]
            for child in snapshot.children.allObjects as? [DataSnapshot] ?? [] {
                guard let roomCode = child.key as String?,
                    let dict = child.value as? [String: Any],
                    let room = RoomDto(dict: dict),
                    room.participants.contains(where: { $0.userId == userId })
                else { continue }
                result[roomCode] = room
            }
            onChange(result)
        }
        joinedRoomsHandle = handle
    }

    func placeBid(roomCode: String, userId: String, bidAmount: Int) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).runFirebaseTransaction {
            currentData in
            guard let dict = currentData.value as? [String: Any], var room = RoomDto(dict: dict)
            else { return TransactionResult.success(withValue: currentData) }

            let isCurrentUserOnlyBidder =
                room.activeBidders.count == 1 && room.activeBidders.first == userId
            if isCurrentUserOnlyBidder {
                room.state = RoomState.trumpSelection.rawValue
            }
            room.currentBid = bidAmount
            room.bidWinner = userId
            room.turn = userId
            currentData.value = room.toFirebaseDict()
            return TransactionResult.success(withValue: currentData)
        }
    }

    func passBid(roomCode: String, userId: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).runFirebaseTransaction {
            currentData in
            guard let dict = currentData.value as? [String: Any], var room = RoomDto(dict: dict)
            else { return TransactionResult.success(withValue: currentData) }

            let remainingBidders = room.activeBidders.filter { $0 != userId }
            let allPassedWithoutBid = remainingBidders.isEmpty && room.bidWinner == nil
            let allPassedWithOneBid = remainingBidders.count == 1 && room.bidWinner != nil

            if allPassedWithoutBid {
                room.state = RoomState.voting.rawValue
                room.reshuffleVotes = [String: String]()
            } else if allPassedWithOneBid {
                room.turn = remainingBidders.first
                room.state = RoomState.trumpSelection.rawValue
            } else {
                room.turn = remainingBidders.first
            }
            room.activeBidders = remainingBidders
            currentData.value = room.toFirebaseDict()
            return TransactionResult.success(withValue: currentData)
        }
    }

    func setTrumpAndFriends(roomCode: String, suit: Suit, friends: [String]) async throws {
        guard !roomCode.isEmpty else { return }
        let updates: [String: Any] = [
            RoomDto.Keys.trumpSuit.rawValue: suit.rawValue,
            RoomDto.Keys.friendCards.rawValue: friends,
            RoomDto.Keys.state.rawValue: RoomState.playing.rawValue,
        ]
        try await roomsRef.child(roomCode).updateChildValues(updates)
    }

    func initializeBidding(roomCode: String, participants: [User], initialBid: Int) async throws {
        guard !roomCode.isEmpty else { return }
        let participantIds = participants.map { $0.userId }
        let updates: [String: Any] = [
            RoomDto.Keys.state.rawValue: RoomState.bidding.rawValue,
            RoomDto.Keys.currentBid.rawValue: initialBid,
            RoomDto.Keys.turn.rawValue: participantIds.first as Any,
            RoomDto.Keys.activeBidders.rawValue: participantIds,
            RoomDto.Keys.bidWinner.rawValue: NSNull(),
            RoomDto.Keys.reshuffleVotes.rawValue: NSNull(),
        ]
        try await roomsRef.child(roomCode).updateChildValues(updates)
    }

    func setRoundWinner(roomCode: String, winnerId: String?) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child(RoomDto.Keys.roundWinner.rawValue)
            .setValue(winnerId ?? NSNull())
    }

    func updateFriendCardTracking(
        roomCode: String, playCount: [String: Int], owners: [String: String]
    ) async throws {
        guard !roomCode.isEmpty else { return }
        let updates: [String: Any] = [
            RoomDto.Keys.friendCardPlayCount.rawValue: playCount,
            RoomDto.Keys.friendCardOwners.rawValue: owners,
        ]
        try await roomsRef.child(roomCode).updateChildValues(updates)
    }

    func initializeVoting(roomCode: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).runFirebaseTransaction {
            currentData in
            guard let dict = currentData.value as? [String: Any], var room = RoomDto(dict: dict)
            else { return TransactionResult.success(withValue: currentData) }

            room.state = RoomState.voting.rawValue
            room.reshuffleVotes = [String: String]()
            currentData.value = room.toFirebaseDict()
            return TransactionResult.success(withValue: currentData)
        }
    }

    func castReshuffleVote(roomCode: String, userId: String, vote: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).runFirebaseTransaction {
            currentData in
            guard let dict = currentData.value as? [String: Any], var room = RoomDto(dict: dict)
            else { return TransactionResult.success(withValue: currentData) }

            room.reshuffleVotes[userId] = vote
            if room.reshuffleVotes.count == room.participants.count {
                let participantIds = room.participants.map { $0.userId }
                let bidVotes = room.reshuffleVotes.filter { $0.value == MainViewModel.voteBid }

                if bidVotes.isEmpty {
                    let deck = DeckGenerator.generateDeck(playerCount: participantIds.count)
                    let playerHands = DeckGenerator.distributeCards(
                        deck: deck, participants: participantIds)
                    room.state = RoomState.bidding.rawValue
                    room.playingCards = playerHands.mapValues { CardSerializer.toJsonList($0) }
                    room.turn = participantIds.first
                    room.activeBidders = participantIds
                    room.bidWinner = nil
                    room.reshuffleVotes = [String: String]()
                } else if bidVotes.count == 1 {
                    let winnerId = bidVotes.keys.first
                    room.state = RoomState.bidding.rawValue
                    room.turn = winnerId
                    room.bidWinner = winnerId
                    room.reshuffleVotes = [String: String]()
                } else {
                    let deck = DeckGenerator.generateDeck(playerCount: participantIds.count)
                    let playerHands = DeckGenerator.distributeCards(
                        deck: deck, participants: participantIds)
                    room.state = RoomState.bidding.rawValue
                    room.playingCards = playerHands.mapValues { CardSerializer.toJsonList($0) }
                    room.turn = participantIds.first
                    room.activeBidders = participantIds
                    room.bidWinner = nil
                    room.reshuffleVotes = [String: String]()
                }
            }
            currentData.value = room.toFirebaseDict()
            return TransactionResult.success(withValue: currentData)
        }
    }

    func sendCommunication(roomCode: String, communication: Communication?) async throws {
        guard !roomCode.isEmpty else { return }
        let updates: [String: Any] = [
            RoomDto.Keys.currentCommunication.rawValue: communication?.toFirebaseDict() ?? NSNull()
        ]
        try await roomsRef.child(roomCode).updateChildValues(updates)
    }

    func removeRoomListener() {
        if let handle = roomObserverHandle, let roomCode = currentRoomCode,
            !roomCode.isEmpty
        {
            roomsRef.child(roomCode).removeObserver(withHandle: handle)
        }
        roomObserverHandle = nil
        currentRoomCode = nil
    }

    func removeAllListeners() {
        removeRoomListener()

        if let handle = availableRoomsHandle {
            roomsRef
                .queryOrdered(byChild: RoomDto.Keys.state.rawValue)
                .queryEqual(toValue: RoomState.waiting.rawValue)
                .removeObserver(withHandle: handle)
            availableRoomsHandle = nil
        }

        if let handle = joinedRoomsHandle {
            roomsRef.removeObserver(withHandle: handle)
            joinedRoomsHandle = nil
        }
    }

    private func generateRoomCode() -> String {
        let chars = Array(Constants.allChars)
        return (0..<Constants.roomCodeLength)
            .map { _ in String(chars[Int.random(in: 0..<chars.count)]) }
            .joined()
    }

    private static func stringList(from value: Any?) -> [String] {
        if let list = value as? [String] {
            return list
        }
        if let list = value as? [Any] {
            return list.compactMap { $0 as? String }
        }
        return []
    }
}

//MARK: -
//MARK: - DatabaseReference + transaction helper

extension DatabaseReference {

    @discardableResult
    func runFirebaseTransaction(
        _ block: @escaping (MutableData) -> TransactionResult
    ) async throws -> DataSnapshot {
        try await withCheckedThrowingContinuation { continuation in
            self.runTransactionBlock(block) { error, committed, snapshot in
                if let error {
                    continuation.resume(throwing: error)
                } else if committed, let snapshot {
                    continuation.resume(returning: snapshot)
                } else {
                    continuation.resume(
                        throwing: NSError(
                            domain: "GameRepository",
                            code: -3,
                            userInfo: [
                                NSLocalizedDescriptionKey:
                                    "Transaction not committed"
                            ]
                        )
                    )
                }
            }
        }
    }
}
