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
            guard var dict = currentData.value as? [String: Any],
                let room = RoomDto(dict: dict)
            else { return TransactionResult.abort() }

            // Already a participant → no-op
            if room.participants.contains(where: { $0.userId == user.userId }) {
                return TransactionResult.success(withValue: currentData)
            }
            // Only joinable when WAITING
            guard room.state == RoomState.waiting.rawValue else {
                return TransactionResult.abort()
            }

            let participants = room.participants + [user]
            dict["participants"] = participants.map { $0.toFirebaseDict() }
            currentData.value = dict
            return TransactionResult.success(withValue: currentData)
        }
    }

    func updateState(roomCode: String, state: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child("state").setValue(state)
    }

    func updateParticipants(roomCode: String, participants: [User]) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child("participants")
            .setValue(participants.map { $0.toFirebaseDict() })
    }

    func setTrumpSuit(roomCode: String, suit: Suit) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child("trumpSuit").setValue(
            suit.rawValue
        )
    }

    func updateTurn(roomCode: String, userId: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child("turn").setValue(userId)
    }

    func setPlayerHands(roomCode: String, hands: [String: [Card]]) async throws {
        guard !roomCode.isEmpty else { return }
        let serialized = hands.mapValues { CardSerializer.toJsonList($0) }
        try await roomsRef.child(roomCode).child("playingCards").setValue(
            serialized
        )
    }

    func setCurrentGameCards(roomCode: String, cards: [PlayedCardDto])
        async throws
    {
        guard !roomCode.isEmpty else { return }
        let serialized = cards.map { $0.toFirebaseDict() }
        try await roomsRef.child(roomCode).child("currentGame").setValue(
            serialized
        )
    }

    func addWinningCards(roomCode: String, userId: String, cardsWon: [Card]) async throws {
        guard !roomCode.isEmpty, !userId.isEmpty else { return }
        let serializedCards = CardSerializer.toJsonList(cardsWon)
        try await roomsRef.child(roomCode).child("winningCards").runFirebaseTransaction {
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
            guard var dict = currentData.value as? [String: Any],
                let room = RoomDto(dict: dict)
            else { return TransactionResult.success(withValue: currentData) }

            if room.host == userId {
                currentData.value = NSNull()
            } else {
                let filtered = room.participants.filter { $0.userId != userId }
                dict["participants"] = filtered.map { $0.toFirebaseDict() }
                currentData.value = dict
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
            .queryOrdered(byChild: "state")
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
            guard var dict = currentData.value as? [String: Any] else {
                return TransactionResult.success(withValue: currentData)
            }
            dict["currentBid"] = bidAmount
            dict["bidWinner"] = userId
            currentData.value = dict
            return TransactionResult.success(withValue: currentData)
        }
    }

    func passBid(roomCode: String, userId: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).runFirebaseTransaction {
            currentData in
            guard var dict = currentData.value as? [String: Any] else {
                return TransactionResult.success(withValue: currentData)
            }
            if var bidders = dict["activeBidders"] as? [String] {
                bidders.removeAll { $0 == userId }
                dict["activeBidders"] = bidders
            }
            currentData.value = dict
            return TransactionResult.success(withValue: currentData)
        }
    }

    func setTrumpAndFriends(roomCode: String, suit: Suit, friends: [String]) async throws {
        guard !roomCode.isEmpty else { return }
        let updates: [String: Any] = [
            "trumpSuit": suit.rawValue,
            "friendCards": friends,
            "state": RoomState.playing.rawValue,
        ]
        try await roomsRef.child(roomCode).updateChildValues(updates)
    }

    func initializeBidding(roomCode: String, participants: [User], initialBid: Int) async throws {
        guard !roomCode.isEmpty else { return }
        let participantIds = participants.map { $0.userId }
        let updates: [String: Any] = [
            "state": RoomState.bidding.rawValue,
            "currentBid": initialBid,
            "turn": participantIds.first as Any,
            "activeBidders": participantIds,
            "bidWinner": NSNull(),
            "reshuffleVotes": NSNull(),
        ]
        try await roomsRef.child(roomCode).updateChildValues(updates)
    }

    func setRoundWinner(roomCode: String, winnerId: String?) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).child("roundWinner")
            .setValue(winnerId ?? NSNull())
    }

    func updateFriendCardTracking(
        roomCode: String, playCount: [String: Int], owners: [String: String]
    ) async throws {
        guard !roomCode.isEmpty else { return }
        let updates: [String: Any] = [
            "friendCardPlayCount": playCount,
            "friendCardOwners": owners,
        ]
        try await roomsRef.child(roomCode).updateChildValues(updates)
    }

    func initializeVoting(roomCode: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).runFirebaseTransaction {
            currentData in
            guard var dict = currentData.value as? [String: Any] else {
                return TransactionResult.success(withValue: currentData)
            }
            dict["state"] = RoomState.voting.rawValue
            dict["reshuffleVotes"] = [String: String]()
            currentData.value = dict
            return TransactionResult.success(withValue: currentData)
        }
    }

    func castReshuffleVote(roomCode: String, userId: String, vote: String) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode)
            .child("reshuffleVotes")
            .child(userId)
            .setValue(vote)
    }

    func sendCommunication(roomCode: String, communication: Communication?) async throws {
        guard !roomCode.isEmpty else { return }
        try await roomsRef.child(roomCode).runFirebaseTransaction {
            currentData in
            guard var dict = currentData.value as? [String: Any] else {
                return TransactionResult.success(withValue: currentData)
            }
            if let comm = communication {
                dict["currentCommunication"] = comm.toFirebaseDict()
            } else {
                dict["currentCommunication"] = NSNull()
            }
            currentData.value = dict
            return TransactionResult.success(withValue: currentData)
        }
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
                .queryOrdered(byChild: "state")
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
