import Combine
import FirebaseAuth
import Foundation

@MainActor
final class MainViewModel: BaseViewModel {

    static let voteReshuffle = "RESHUFFLE"
    static let voteBid = "BID"

    private let gameRepository: any GameRepository
    private let authRepository: any AuthRepository
    private let settingsRepository: any SettingsRepository
    private let networkHelper: NetworkHelper
    private let commFactory: any CommFactory

    @Published var startDestination: AppDestination = .splash
    @Published var uiState: GameUiState = GameUiState()
    @Published var username: String = ""
    @Published var user: User = User()
    @Published var joinedRooms: [GameUiState] = []
    @Published var searchQuery: String = ""
    @Published var isShowingOnboardingFromProfile: Bool = false
    @Published var isFloatingButtonExtended: Bool = false
    @Published var isShowingCommsDialog: Bool = false
    @Published var currentHomeScreenType: HomeScreenType = .availableRooms
    @Published var availableUpdateVersion: String? = nil
    @Published var appStoreURL: String? = nil
    @Published private var availableRooms: [GameUiState] = []
    @Published var filteredAvailableRooms: [GameUiState] = []
    @Published var selectedCard: Card? = nil

    var isPlayingCard = false
    private var floatingButtonExpandTask: Task<Void, Never>? = nil
    private var authStateHandle: AuthStateDidChangeListenerHandle? = nil
    private var hasCheckedForUpdate = false

    private var commStringFactory: any CommStringFactory {
        let type: CommType =
            switch voiceLanguage {
            case "gu": .gujarati
            case "hi": .hindi
            case "en-GB": .englishUK
            default: .englishUS
            }
        return commFactory.getCommStringFactory(type: type)
    }

    var gameCommunications: [String] { commStringFactory.getStrings() }

    // MARK: -
    // MARK: - Initializer

    init(
        gameRepository: any GameRepository,
        authRepository: any AuthRepository,
        settingsRepository: any SettingsRepository,
        textToSpeechHelper: TextToSpeechHelper,
        networkHelper: NetworkHelper,
        commFactory: any CommFactory
    ) {
        self.gameRepository = gameRepository
        self.authRepository = authRepository
        self.settingsRepository = settingsRepository
        self.networkHelper = networkHelper
        self.commFactory = commFactory

        super.init(settingsRepository: settingsRepository, textToSpeechHelper: textToSpeechHelper)

        Publishers.CombineLatest($searchQuery, $availableRooms)
            .map { query, rooms -> [GameUiState] in
                guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return rooms }
                return rooms.filter { room in
                    room.roomCode.localizedCaseInsensitiveContains(query)
                        || room.getHostname().localizedCaseInsensitiveContains(query)
                }
            }
            .receive(on: DispatchQueue.main)
            .assign(to: &$filteredAvailableRooms)

        authStateHandle = authRepository.addAuthStateListener { [weak self] firebaseUser in
            guard let self else { return }
            Task { @MainActor [weak self] in
                await self?.handleAuthStateChange(firebaseUser: firebaseUser)
            }
        }
    }

    // MARK: -
    // MARK: - Lifecycle

    isolated deinit {
        if let handle = authStateHandle {
            authRepository.removeAuthStateListener(handle)
        }
        textToSpeechHelper.release()
    }

    // MARK: -
    // MARK: - Public functions

    func addTextToSpeechInitListener(_ listener: @escaping () -> Void) {
        textToSpeechHelper.addInitListener(listener)
    }

    func setIsShowingOnboardingFromProfile(_ isShowingFromProfile: Bool) {
        isShowingOnboardingFromProfile = isShowingFromProfile
    }

    func onOnboardingCompleted() {
        Task {
            settingsRepository.setOnboardingCompleted(true)
        }
    }

    func onSearchQueryChange(_ query: String) {
        searchQuery =
            query
            .filter { !$0.isWhitespace }
            .uppercased()
    }

    func createRoom() {
        Task {
            let result = await runWithProcessing { [self] in
                try await gameRepository.createRoom(user: user)
            }
            if case .success(let roomCode) = result {
                connectToRoom(roomCode: roomCode)
            }
        }
    }

    func joinRoom(roomCode: String) {
        Task {
            let result = await runWithProcessing { [self] in
                try await gameRepository.joinRoom(roomCode: roomCode, user: user)
            }
            if case .success = result {
                connectToRoom(roomCode: roomCode)
            }
        }
    }

    func leaveRoom(roomCode: String) {
        Task {
            _ = await runWithProcessing { [self] in
                try await gameRepository.leaveRoom(roomCode: roomCode, userId: user.userId)
            }
            exitGame()
        }
    }

    func removeCurrentRoomListener() {
        gameRepository.removeRoomListener()
        exitGame()
    }

    func exitGame() {
        uiState = GameUiState()
    }

    func startGame() {
        Task {
            let currentState = uiState
            let shuffledParticipants = currentState.participants.shuffled()
            let participantsSize = shuffledParticipants.count
            let deck = DeckGenerator.generateDeck(playerCount: participantsSize)
            let initialBid = DeckGenerator.getInitialBid(playerCount: participantsSize)
            let playerHands = distributeCards(
                deck: deck, participants: shuffledParticipants.map { $0.userId })

            _ = await runWithProcessing { [self] in
                try await gameRepository.updateParticipants(
                    roomCode: currentState.roomCode,
                    participants: shuffledParticipants
                )
                try await gameRepository.setPlayerHands(
                    roomCode: currentState.roomCode,
                    hands: playerHands
                )
                try await gameRepository.initializeBidding(
                    roomCode: currentState.roomCode,
                    participants: shuffledParticipants,
                    initialBid: initialBid
                )
            }
        }
    }

    func placeBid(amount: Int) {
        Task {
            let roomCode = uiState.roomCode
            let isCurrentUserOnlyBidder =
                uiState.activeBidders.count == 1
                && uiState.activeBidders.first == user.userId

            _ = await runWithProcessing { [self] in
                try await gameRepository.placeBid(
                    roomCode: roomCode,
                    userId: user.userId,
                    bidAmount: amount
                )
                if isCurrentUserOnlyBidder {
                    try await gameRepository.updateTurn(roomCode: roomCode, userId: user.userId)
                    try await gameRepository.updateState(
                        roomCode: roomCode,
                        state: RoomState.trumpSelection.rawValue
                    )
                }
            }
        }
    }

    func passBid() {
        Task {
            let currentRoomCode = uiState.roomCode
            let remainingBidders = uiState.activeBidders.filter { $0 != user.userId }
            let allPassedWithoutBid = remainingBidders.isEmpty && uiState.bidWinner == nil
            let allPassedWithOneBid = remainingBidders.count == 1 && uiState.bidWinner != nil

            _ = await runWithProcessing { [self] in
                if allPassedWithoutBid {
                    try await gameRepository.passBid(roomCode: currentRoomCode, userId: user.userId)
                    try await gameRepository.initializeVoting(roomCode: currentRoomCode)
                } else if allPassedWithOneBid {
                    try await gameRepository.updateTurn(
                        roomCode: currentRoomCode,
                        userId: remainingBidders[0]
                    )
                    try await gameRepository.updateState(
                        roomCode: currentRoomCode,
                        state: RoomState.trumpSelection.rawValue
                    )
                } else {
                    try await gameRepository.passBid(roomCode: currentRoomCode, userId: user.userId)
                }
            }
        }
    }

    func castVote(vote: String) {
        let state = uiState
        Task {
            _ = await runWithProcessing { [self] in
                try await gameRepository.castReshuffleVote(
                    roomCode: state.roomCode, userId: user.userId, vote: vote)
                if uiState.reshuffleVotes.count == state.participants.count {
                    try await resolveVoting()
                }
            }
        }
    }

    func setTrumpSuitAndPlayer(suit: Suit, friends: [String]) {
        Task {
            _ = await runWithProcessing { [self] in
                try await gameRepository.setTrumpAndFriends(
                    roomCode: uiState.roomCode, suit: suit, friends: friends)
            }
        }
    }

    func onCardClicked(card: Card) {
        let isInPlayingState = uiState.state == RoomState.playing.rawValue
        let isCurrentUserTurn = uiState.turn == user.userId
        let isCardAlreadySelected = selectedCard == card

        if !isInPlayingState {
            selectedCard = selectedCard == card ? nil : card
        } else if !isCurrentUserTurn {
            showToast(.message(AppStrings.notYourTurn))
        } else if !isCardAlreadySelected {
            selectedCard = card
        } else if !isValidMove(card: card) {
            showToast(.message(AppStrings.mustFollowSuit))
        } else if isPlayingCard {
            return
        } else {
            playCard(card: card)
            selectedCard = nil
        }
    }

    func getCurrentUserScore() -> Int {
        (uiState.winningCards[user.userId] ?? []).reduce(0) { $0 + $1.points }
    }

    func buildTeams(state: GameUiState) -> (bidderTeam: TeamDetails, nonBidderTeam: TeamDetails) {
        let biddingPlayers = state.getBiddingTeamPlayers()
        let nonBiddingPlayers = state.getNonBiddingTeamPlayers()
        return (
            bidderTeam: TeamDetails(
                name: GameUiState.bidderTeam,
                score: biddingPlayers.reduce(0) { $0 + $1.score },
                players: biddingPlayers
            ),
            nonBidderTeam: TeamDetails(
                name: GameUiState.nonBidderTeam,
                score: nonBiddingPlayers.reduce(0) { $0 + $1.score },
                players: nonBiddingPlayers
            )
        )
    }

    func startFloatingButtonExpandJob() {
        floatingButtonExpandTask?.cancel()
        floatingButtonExpandTask = Task { [weak self] in
            guard let self else { return }
            self.isFloatingButtonExtended = true
            try? await Task.sleep(for: .milliseconds(3000))
            guard !Task.isCancelled else { return }
            self.isFloatingButtonExtended = false
        }
    }

    func shouldShowCommsDialog(_ isShowing: Bool) {
        isShowingCommsDialog = isShowing
    }

    func sendCommunication(message: String) {
        Task {
            let communication = Communication(
                senderId: user.userId,
                message: message,
                voiceLanguage: voiceLanguage,
                voiceName: voiceName,
                languageCode: languageCode,
                countryCode: countryCode
            )

            if uiState.currentCommunication == nil {
                await runSendCommunicationJob(communication: communication)
                return
            }

            var retryCount = 0
            var didSend = false
            while retryCount <= 3 {
                try? await Task.sleep(for: .milliseconds(2000))
                if uiState.currentCommunication == nil {
                    await runSendCommunicationJob(communication: communication)
                    didSend = true
                    break
                }
                retryCount += 1
            }
            if !didSend {
                await runSendCommunicationJob(communication: communication)
            }
        }
    }

    func speak(communication: Communication) {
        Task {
            let isSelf = communication.senderId == user.userId
            if !isSelf {
                setLanguageAndVoice(
                    voiceLanguage: communication.voiceLanguage,
                    voiceName: communication.voiceName,
                    languageCode: communication.languageCode,
                    countryCode: communication.countryCode
                )
                try? await Task.sleep(for: .milliseconds(300))
            }

            textToSpeechHelper.speak(communication.message)

            if !isSelf {
                setLanguageAndVoice(
                    voiceLanguage: voiceLanguage,
                    voiceName: voiceName,
                    languageCode: languageCode,
                    countryCode: countryCode
                )
            }
        }
    }

    func setCurrentHomeScreenType(_ type: HomeScreenType) {
        currentHomeScreenType = type
    }

    // MARK: -
    // MARK: - Private functions

    private func handleAuthStateChange(firebaseUser: FirebaseAuth.User?) async {
        let hasCompletedOnboarding = await withCheckedContinuation { continuation in
            settingsRepository.hasCompletedOnboarding
                .first()
                .sink { value in continuation.resume(returning: value) }
                .store(in: &cancellables)
        }

        await checkForUpdateIfNeeded()

        if !networkHelper.isNetworkAvailable() {
            startDestination = .internetNotAvailable
        } else if !hasCompletedOnboarding {
            startDestination = .onboarding
        } else if let currentUser = firebaseUser {
            startDestination = .home
            loadCurrentUser()
            observeAvailableRooms(userId: currentUser.uid)
        } else {
            startDestination = .auth
        }
    }

    private func checkForUpdateIfNeeded() async {
        guard networkHelper.isNetworkAvailable() else { return }
        guard !hasCheckedForUpdate else { return }
        hasCheckedForUpdate = true

        guard
            let bundleID = Bundle.main.bundleIdentifier,
            let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
            var components = URLComponents(string: "https://itunes.apple.com/lookup")
        else {
            return
        }

        components.queryItems = [
            URLQueryItem(name: "bundleId", value: bundleID),
            URLQueryItem(name: "country", value: "US")
        ]

        guard let url = components.url else { return }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let results = json?["results"] as? [[String: Any]]
            guard
                let appData = results?.first,
                let latestVersion = appData["version"] as? String,
                let trackViewURL = appData["trackViewUrl"] as? String
            else {
                return
            }

            guard isVersion(latestVersion, newerThan: currentVersion) else { return }
            availableUpdateVersion = latestVersion
            appStoreURL = trackViewURL
        } catch {
            return
        }
    }

    private func isVersion(_ lhs: String, newerThan rhs: String) -> Bool {
        let lhsParts = lhs.split(separator: ".").compactMap { Int($0) }
        let rhsParts = rhs.split(separator: ".").compactMap { Int($0) }
        let count = max(lhsParts.count, rhsParts.count)

        for index in 0..<count {
            let left = index < lhsParts.count ? lhsParts[index] : 0
            let right = index < rhsParts.count ? rhsParts[index] : 0

            if left > right { return true }
            if left < right { return false }
        }

        return false
    }

    private func setLanguageAndVoice(
        voiceLanguage: String,
        voiceName: String,
        languageCode: String,
        countryCode: String
    ) {
        if let voice = textToSpeechHelper.getVoices(
            languageCode: languageCode, countryCode: countryCode
        )
        .first(where: { $0.name == voiceName }) {
            textToSpeechHelper.setLanguage(voiceLanguage)
            textToSpeechHelper.setVoice(voice)
        }
    }

    private func runSendCommunicationJob(communication: Communication?) async {
        try? await gameRepository.sendCommunication(
            roomCode: uiState.roomCode, communication: communication)
        try? await Task.sleep(for: .milliseconds(3500))
        try? await gameRepository.sendCommunication(roomCode: uiState.roomCode, communication: nil)
    }

    private func loadCurrentUser() {
        Task {
            do {
                for try await user in authRepository.getUserData() {
                    self.user = user
                }
            } catch {
                onFailure(error)
            }
        }
    }

    private func observeAvailableRooms(userId: String) {
        gameRepository.observeAvailableRooms(userId: userId) { [weak self] rooms in
            Task { @MainActor [weak self] in
                self?.availableRooms = rooms.sortedDescendingByCreatedTime()
            }
        }
        gameRepository.observeJoinedRooms(userId: userId) { [weak self] rooms in
            Task { @MainActor [weak self] in
                self?.joinedRooms = rooms.sortedDescendingByCreatedTime()
            }
        }
    }

    private func connectToRoom(roomCode: String) {
        Task {
            do {
                for try await dto in gameRepository.observeRoom(roomCode: roomCode) {
                    onObserveRoomSuccess(roomCode: roomCode, roomDto: dto)
                    endProcessing()
                }
            } catch {
                removeCurrentRoomListener()
                onFailure(error)
                endProcessing()
            }
        }
    }

    private func resolveVoting() async throws {
        let state = uiState
        let participantIds = state.participants.map { $0.userId }
        let bidVotes = state.reshuffleVotes.filter { $0.value == MainViewModel.voteBid }

        if bidVotes.isEmpty {
            let deck = DeckGenerator.generateDeck(playerCount: participantIds.count)
            let playerHands = distributeCards(deck: deck, participants: participantIds)
            try await gameRepository.setPlayerHands(roomCode: state.roomCode, hands: playerHands)
            try await gameRepository.initializeBidding(
                roomCode: state.roomCode,
                participants: state.participants,
                initialBid: state.currentBid
            )
        } else if bidVotes.count == 1 {
            let winnerId = bidVotes.keys.first!
            try await gameRepository.placeBid(
                roomCode: state.roomCode,
                userId: winnerId,
                bidAmount: state.currentBid
            )
            try await gameRepository.updateTurn(
                roomCode: state.roomCode,
                userId: winnerId
            )
            try await gameRepository.updateState(
                roomCode: state.roomCode,
                state: RoomState.trumpSelection.rawValue
            )
        } else {
            try await gameRepository.initializeBidding(
                roomCode: state.roomCode,
                participants: state.participants,
                initialBid: state.currentBid
            )
        }
    }

    private func distributeCards(deck: [Card], participants: [String]) -> [String: [Card]] {
        let cardsPerPlayer = deck.count / participants.count
        var result: [String: [Card]] = [:]
        for (index, player) in participants.enumerated() {
            let start = index * cardsPerPlayer
            let end = start + cardsPerPlayer
            result[player] = Array(deck[start..<end])
                .sorted { lhs, rhs in
                    if lhs.suit.rawValue != rhs.suit.rawValue {
                        return lhs.suit.rawValue < rhs.suit.rawValue
                    }
                    return lhs.rank.rawValue < rhs.rank.rawValue
                }
        }
        return result
    }

    private func isValidMove(card: Card) -> Bool {
        let state = uiState
        guard !state.currentGame.isEmpty else { return true }
        let leadSuit = state.currentGame[0].suit
        let playerHand = state.playingCards[state.turn ?? ""] ?? []
        if playerHand.contains(where: { $0.suit == leadSuit }) {
            return card.suit == leadSuit
        }
        return true
    }

    private func playCard(card: Card) {
        let state = uiState
        guard state.turn == user.userId else { return }

        Task {
            _ = await runWithProcessing { [self] in
                isPlayingCard = true
                defer { isPlayingCard = false }

                let newHand = try await removeCardFromPlayerHand(card: card)
                let newTable = try await addCardToCurrentTable(card: card)

                if newTable.count == state.participants.count {
                    try? await Task.sleep(for: .milliseconds(3000))
                    let winner = try await determineWinner(table: newTable)

                    try? await Task.sleep(for: .milliseconds(3000))
                    try await gameRepository.setRoundWinner(roomCode: state.roomCode, winnerId: nil)

                    let cardsOnTable = newTable.compactMap { $0.toPlayedCard()?.card }
                    try await gameRepository.addWinningCards(
                        roomCode: state.roomCode,
                        userId: winner,
                        cardsWon: cardsOnTable
                    )
                    try await trackFriendCards(
                        roomCode: state.roomCode,
                        playedCards: newTable.compactMap { $0.toPlayedCard() }
                    )

                    try await gameRepository.setCurrentGameCards(
                        roomCode: state.roomCode,
                        cards: []
                    )

                    if newHand.isEmpty {
                        try await gameRepository.updateState(
                            roomCode: state.roomCode,
                            state: RoomState.result.rawValue
                        )
                    } else {
                        try await gameRepository.updateTurn(
                            roomCode: state.roomCode,
                            userId: winner
                        )
                    }
                } else {
                    let participantIds = state.participants.map { $0.userId }
                    let currentIndex = participantIds.firstIndex(of: user.userId) ?? 0
                    let nextIndex = (currentIndex + 1) % participantIds.count
                    try await gameRepository.updateTurn(
                        roomCode: state.roomCode,
                        userId: participantIds[nextIndex]
                    )
                }
            }
        }
    }

    private func trackFriendCards(
        roomCode: String,
        playedCards: [(playerId: String, card: Card)]
    ) async throws {
        let state = uiState
        let friendCards = state.friendCards
        guard !friendCards.isEmpty else { return }

        var playCount = state.friendCardPlayCount
        var owners = state.friendCardOwners

        for (player, card) in playedCards {
            let cardKey = "\(card.suit.symbol)\(card.rank.shortName)"
            let currentCount = (playCount[cardKey] ?? 0) + 1
            playCount[cardKey] = currentCount

            let friendCardString = "\(cardKey) (\(currentCount.toOrdinal()))"
            if friendCards.contains(friendCardString) && owners[friendCardString] == nil {
                owners[friendCardString] = player
            }
        }

        try await gameRepository.updateFriendCardTracking(
            roomCode: roomCode, playCount: playCount, owners: owners)
    }

    private func sortedDescendingByCreatedTime(_ rooms: [String: RoomDto]) -> [GameUiState] {
        return
            rooms
            .sorted { lhs, rhs in
                let lDate = RoomDto.parseCreatedAt(lhs.value.createdAt) ?? .distantPast
                let rDate = RoomDto.parseCreatedAt(rhs.value.createdAt) ?? .distantPast
                return lDate > rDate
            }
            .map { $0.value.toUiState(roomCode: $0.key) }
    }

    private func onObserveRoomSuccess(roomCode: String, roomDto: RoomDto) {
        uiState = roomDto.toUiState(roomCode: roomCode)
    }

    private func removeCardFromPlayerHand(card: Card) async throws -> [Card] {
        let state = uiState
        var currentHand = state.playingCards[user.userId] ?? []
        currentHand.removeAll { $0 == card }
        var allHands = state.playingCards
        allHands[user.userId] = currentHand
        try await gameRepository.setPlayerHands(roomCode: state.roomCode, hands: allHands)
        return currentHand
    }

    private func addCardToCurrentTable(card: Card) async throws -> [PlayedCardDto] {
        let state = uiState
        var newTable = state.currentGameWithPlayer.map {
            PlayedCardDto(player: $0.0, card: CardSerializer.toJson($0.1))
        }
        newTable.append(PlayedCardDto(player: user.userId, card: CardSerializer.toJson(card)))
        try await gameRepository.setCurrentGameCards(roomCode: state.roomCode, cards: newTable)
        return newTable
    }

    private func determineWinner(table: [PlayedCardDto]) async throws -> String {
        let state = uiState
        let playedCards = table.compactMap { $0.toPlayedCard() }
        guard let trumpRaw = state.trumpSuit,
            let trumpSuit = Suit(rawValue: trumpRaw),
            !playedCards.isEmpty
        else { return "" }

        let leadSuit = playedCards[0].card.suit
        var candidates = playedCards.filter { $0.card.suit == trumpSuit }
        if candidates.isEmpty {
            candidates = playedCards.filter { $0.card.suit == leadSuit }
        }
        guard !candidates.isEmpty else { return "" }

        let maxRank = candidates.map { $0.card.rank.rawValue }.max()!
        let highestCards = candidates.filter { $0.card.rank.rawValue == maxRank }
        let winner = highestCards.last!.playerId

        try await gameRepository.setRoundWinner(roomCode: state.roomCode, winnerId: winner)
        return winner
    }

    private func startProcessing() {
        guard !uiState.isProcessing else { return }
        uiState.isProcessing = true
    }

    private func endProcessing() {
        guard uiState.isProcessing else { return }
        uiState.isProcessing = false
    }

    private func runWithProcessing<T>(
        _ block: () async throws -> T
    ) async -> Result<T, Error> {
        startProcessing()
        do {
            let value = try await block()
            endProcessing()
            return .success(value)
        } catch {
            onFailure(error)
            endProcessing()
            return .failure(error)
        }
    }
}

// MARK: -
// MARK: - [String: RoomDto] sort helper extension

extension Dictionary where Key == String, Value == RoomDto {
    fileprivate func sortedDescendingByCreatedTime() -> [GameUiState] {
        return
            self
            .sorted { lhs, rhs in
                let lDate = RoomDto.parseCreatedAt(lhs.value.createdAt) ?? .distantPast
                let rDate = RoomDto.parseCreatedAt(rhs.value.createdAt) ?? .distantPast
                return lDate > rDate
            }
            .map { $0.value.toUiState(roomCode: $0.key) }
    }
}
