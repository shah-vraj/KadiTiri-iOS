import SwiftUI

// MARK: -
// MARK: - GameView

struct GameView: View {

    @ObservedObject var viewModel: MainViewModel
    @EnvironmentObject private var keyboardObserver: KeyboardObserver
    @State var myScore: Int
    @State private var isShowingGameInfo = false

    private var sortedHand: [Card] {
        let hand = viewModel.uiState.playingCards[viewModel.user.userId] ?? []
        return hand.sorted {
            if $0.suit.order != $1.suit.order {
                return $0.suit.order < $1.suit.order
            }
            return $0.rank.rawValue < $1.rank.rawValue
        }
    }

    private var commSenderName: String {
        viewModel.uiState.currentCommunication.flatMap { comm in
            viewModel.uiState.getUsernameFromId(comm.senderId).isEmpty
                ? nil
                : viewModel.uiState.getUsernameFromId(comm.senderId)
        } ?? ""
    }

    private var localizedMessage: String {
        viewModel.uiState.currentCommunication?.message ?? ""
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {

                TopBannerAd()

                ZStack {
                    Color.appPrimary.ignoresSafeArea()

                    VStack(alignment: .center, spacing: 0) {
                        GameTopInfo(
                            currentUser: viewModel.user,
                            uiState: viewModel.uiState,
                            onInfoClick: { isShowingGameInfo = true }
                        )

                        CenterContent(uiState: viewModel.uiState, viewModel: viewModel)
                            .padding(.top, 8)

                        if !keyboardObserver.isVisible {
                            GameScreenBottomBar(
                                cards: sortedHand,
                                score: myScore,
                                viewModel: viewModel
                            )
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.bottom, 16)
                }
            }

            if !keyboardObserver.isVisible {
                Button {
                    viewModel.shouldShowCommsDialog(true)
                } label: {
                    Image(systemName: "message.fill")
                        .foregroundStyle(.appOnPrimary)
                        .padding(16)
                        .background(.appSecondary)
                        .clipShape(Circle())
                        .shadow(radius: 6)
                }
                .padding(16)
            }
        }
        .handleToast(viewModel: viewModel)
        .overlay(alignment: .center) {
            WinnerOverlay(
                isVisible: viewModel.uiState.roundWinner != nil,
                username: viewModel.uiState.getRoundWinnerName()
            )
        }
        .overlay {
            if viewModel.isShowingCommsDialog {
                CommunicationsDialog(
                    messages: viewModel.gameCommunications,
                    onDismiss: { viewModel.shouldShowCommsDialog(false) },
                    onMessageSelected: { message in
                        viewModel.sendCommunication(message: message)
                        viewModel.shouldShowCommsDialog(false)
                    }
                )
                .transition(.opacity)
                .zIndex(100)
            }
        }
        .overlay {
            if isShowingGameInfo {
                GameInfoDialog(uiState: viewModel.uiState) { isShowingGameInfo = false }
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    .zIndex(200)
            }
        }
        .overlay(alignment: .top) {
            CommunicationOverlay(
                isVisible: viewModel.uiState.currentCommunication != nil,
                senderName: commSenderName,
                message: localizedMessage
            )
        }
        .onChange(of: viewModel.uiState.winningCards) { _, newValue in
            myScore = viewModel.getCurrentUserScore()
        }
        .onChange(of: viewModel.uiState.currentCommunication) { _, comm in
            //            guard let comm, viewModel.hasVoiceCommsEnabled else { return }
            //            viewModel.speak(communication: comm)
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.isShowingCommsDialog)
        .animation(.easeInOut(duration: 0.2), value: isShowingGameInfo)
    }
}

// MARK: -
// MARK: - GameTopInfo

private struct GameTopInfo: View {

    let currentUser: User
    let uiState: GameUiState
    let onInfoClick: () -> Void

    private var shouldShow: Bool {
        guard uiState.bidWinner != nil else { return false }
        guard uiState.state != RoomState.bidding.rawValue else { return false }
        guard uiState.state != RoomState.voting.rawValue else { return false }
        if uiState.state == RoomState.trumpSelection.rawValue
            && currentUser.userId == uiState.bidWinner
        {
            return false
        }
        return true
    }

    var body: some View {
        if shouldShow {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 10) {
                        Text(uiState.getBidWinnerName())
                            .font(.kadiTitleMedium)
                            .fontWeight(.semibold)
                            .foregroundStyle(.appOnPrimary)

                        Text("\(uiState.currentBid)")
                            .font(.kadiLabelLarge)
                            .fontWeight(.black)
                            .foregroundStyle(.appOnPrimary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(.appOnPrimary.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 6))

                        if let trump = uiState.trumpSuit,
                            let suit = Suit(rawValue: trump)
                        {
                            Text(AppStrings.trump)
                                .font(.kadiTitleMedium)
                                .fontWeight(.semibold)
                                .foregroundStyle(.appOnPrimary)

                            Text(suit.symbol)
                                .font(.system(size: 20))
                                .fontWeight(.bold)
                                .foregroundStyle(suit.color)
                        }
                    }

                    if !uiState.friendCards.isEmpty {
                        FlowLayout(spacing: 6) {
                            ForEach(uiState.friendCards, id: \.self) { friend in
                                let firstChar = String(friend.prefix(1))
                                let remaining = String(friend.dropFirst())

                                Text(
                                    "\(Text(firstChar).foregroundColor(Suit.getSuit(from: String(friend.first ?? "0")).color))\(remaining)"
                                )
                                .font(.system(size: 16))
                                .fontWeight(.bold)
                                .foregroundStyle(.appPrimary)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(.appOnPrimary)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .id(UUID())
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Button(action: onInfoClick) {
                    Image(systemName: "info.circle")
                        .resizable()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(.appOnPrimary)
                }
                .frame(width: 28, height: 28)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(.appOnPrimary.opacity(0.08))
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: 20,
                    bottomTrailingRadius: 20,
                    topTrailingRadius: 0
                )
            )
            .overlay(
                UnevenRoundedRectangle(
                    topLeadingRadius: 0,
                    bottomLeadingRadius: 20,
                    bottomTrailingRadius: 20,
                    topTrailingRadius: 0
                )
                .stroke(.appOnPrimary.opacity(0.15), lineWidth: 0.5)
            )
            .padding(.horizontal, 16)
        }
    }
}

// MARK: -
// MARK: - FlowLayout

private struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
                totalHeight = y
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        totalHeight += rowHeight
        return CGSize(width: maxWidth, height: totalHeight)
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
    ) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: -
// MARK: - GameInfoDialog

private struct GameInfoDialog: View {
    let uiState: GameUiState
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.75).ignoresSafeArea().onTapGesture { onDismiss() }

            VStack(alignment: .leading, spacing: 16) {
                Text(AppStrings.gameDetails)
                    .font(.kadiHeadlineMedium)
                    .fontWeight(.bold)
                    .foregroundStyle(.appOnPrimary)

                if uiState.state != RoomState.bidding.rawValue {
                    InfoRow(label: "Current Bid", value: "\(uiState.currentBid)")
                }

                InfoRow(label: AppStrings.roomCode, value: uiState.roomCode)

                if let trump = uiState.trumpSuit {
                    InfoRow(label: "Trump", value: trump)
                    InfoRow(label: "Bid Winner", value: uiState.getBidWinnerName())
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.appSecondary.opacity(0.95))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(radius: 8)
            .padding(32)
        }
    }
}

// MARK: -
// MARK: - InfoRow

private struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.kadiBodyLarge)
                .foregroundStyle(.appOnPrimary.opacity(0.7))
            Spacer()
            Text(value)
                .font(.kadiBodyLarge)
                .fontWeight(.bold)
                .foregroundStyle(.appOnPrimary)
        }
    }
}

// MARK: -
// MARK: - CenterContent

private struct CenterContent: View {
    let uiState: GameUiState
    @ObservedObject var viewModel: MainViewModel

    private var isMyTurn: Bool { uiState.turn == viewModel.user.userId }

    var body: some View {
        ZStack(alignment: .center) {
            switch uiState.state {
            case RoomState.bidding.rawValue:
                BiddingContent(
                    uiState: uiState,
                    currentUser: viewModel.user,
                    onBid: { viewModel.placeBid(amount: $0) },
                    onPass: { viewModel.passBid() }
                )

            case RoomState.voting.rawValue:
                VotingContent(
                    uiState: uiState,
                    currentUser: viewModel.user,
                    onVote: { viewModel.castVote(vote: $0) }
                )

            case RoomState.trumpSelection.rawValue:
                TrumpSelectionContent(
                    uiState: uiState,
                    currentUser: viewModel.user,
                    onConfirm: { suit, friends in
                        viewModel.setTrumpSuitAndPlayer(suit: suit, friends: friends)
                    },
                    onError: { viewModel.showToast(.message($0)) }
                )

            default:
                TableContent(
                    uiState: uiState,
                    isMyTurn: isMyTurn,
                    currentUsername: viewModel.user.username
                )
            }
        }
    }
}

// MARK: -
// MARK: - GameScreenBottomBar

private struct GameScreenBottomBar: View {
    let cards: [Card]
    let score: Int
    @ObservedObject var viewModel: MainViewModel

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(AppStrings.yourHand)
                    .font(.kadiBodyLarge)
                    .foregroundStyle(.appOnPrimary)

                Spacer()

                Text(AppStrings.myScore(score))
                    .font(.kadiBodyLarge)
                    .fontWeight(.bold)
                    .foregroundStyle(.appOnPrimary)
            }
            .padding(.leading, 16)
            .padding(.top, 8)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: -45) {
                    ForEach(cards, id: \.uniqueId) { card in
                        let isSelected = viewModel.selectedCard == card
                        PlayingCardView(
                            card: card,
                            onClick: { viewModel.onCardClicked(card: $0) }
                        )
                        .offset(y: isSelected ? -30 : 0)
                        .animation(.easeInOut(duration: 0.2), value: isSelected)
                    }
                }
                .id(UUID())
                .padding(.horizontal, 16)
            }
            .scrollClipDisabled()
            .frame(height: 160)
            .padding(.vertical, 16)
        }
        .padding(.horizontal, 16)
    }
}

// MARK: -
// MARK: - WinnerOverlay

private struct WinnerOverlay: View {
    let isVisible: Bool
    let username: String

    var body: some View {
        if isVisible {
            ZStack {
                Color.black.opacity(0.2).ignoresSafeArea()

                VStack(spacing: 16) {
                    Text(AppStrings.winner)
                        .font(.kadiHeadlineMedium)
                        .fontWeight(.bold)
                        .foregroundStyle(.appOnPrimary)

                    Text(AppStrings.playerWonThisRound(username))
                        .font(.kadiTitleLarge)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.appOnPrimary)
                }
                .padding(32)
                .background(.appSecondary)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(radius: 8)
                .padding(32)
            }
            .transition(.opacity)
            .animation(.easeInOut(duration: 0.3), value: isVisible)
        }
    }
}
