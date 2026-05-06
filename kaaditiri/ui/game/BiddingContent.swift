import SwiftUI

struct BiddingContent: View {

    let uiState: GameUiState
    let currentUser: User
    let onBid: (Int) -> Void
    let onPass: () -> Void

    @State private var customBid: String = ""
    @State private var bidError: String? = nil

    private var maxBid: Int {
        let deckCount = DeckGenerator.numberOfDecks(for: uiState.participants.count)
        return deckCount * DeckGenerator.totalPointsInOneDeck
    }

    private var isStillBidding: Bool {
        uiState.activeBidders.contains(currentUser.userId)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 16) {
                    Text(AppStrings.biddingPhase)
                        .font(.kadiHeadlineMedium)
                        .fontWeight(.bold)
                        .foregroundStyle(.appPrimary)

                    BiddingStatusHeader(
                        participants: uiState.participants,
                        activeBidders: uiState.activeBidders
                    )
                    .frame(maxWidth: .infinity)

                    BidInfo(
                        currentBid: uiState.currentBid,
                        bidWinner: uiState.getBidWinnerName()
                    )
                    .frame(maxWidth: .infinity)

                    BidInputBlock(
                        customBid: $customBid,
                        bidError: $bidError,
                        isStillBidding: isStillBidding,
                        maxBid: maxBid,
                        isLoading: uiState.isProcessing
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)

                    if isStillBidding {
                        BidButtonsBlock(
                            customBid: $customBid,
                            bidError: $bidError,
                            currentUserId: currentUser.userId,
                            bidWinner: uiState.bidWinner ?? "",
                            currentBid: uiState.currentBid,
                            maxBid: maxBid,
                            isLoading: uiState.isProcessing,
                            onBid: onBid,
                            onPass: onPass
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 5)
                    }

                    Text(AppStrings.waitingForPlayersToBid)
                        .font(.kadiBodyMedium)
                        .foregroundStyle(.appPrimary)

                    if isStillBidding {
                        FriendInfo(
                            baseFriends: uiState.baseFriends,
                            isBonusFriendThresholdVisible: !uiState.canHaveEvenTeamSize,
                            bonusFriendThreshold: uiState.bonusFriendThreshold
                        )
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(16)
                .background(.appBackground)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(16)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .keyboardDismissToolbar()
        .dismissKeyboardOnTap()
    }
}

private struct BidInfo: View {
    let currentBid: Int
    let bidWinner: String

    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            Text(AppStrings.currentBid(currentBid))
                .font(.kadiTitleLarge)
                .foregroundStyle(.appPrimary)

            Text(AppStrings.bidder(bidWinner))
                .font(.kadiLabelMedium)
                .foregroundStyle(.appPrimary)
        }
    }
}

private struct BidInputBlock: View {
    @Binding var customBid: String
    @Binding var bidError: String?
    let isStillBidding: Bool
    let maxBid: Int
    let isLoading: Bool

    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            if !isStillBidding {
                Text(AppStrings.youPassedThisRound)
                    .font(.kadiTitleSmall)
                    .foregroundStyle(.appPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 16)
            } else {
                BaseTextField(
                    text: Binding(
                        get: { customBid },
                        set: {
                            customBid = $0
                            bidError = nil
                        }
                    ),
                    placeholder: AppStrings.yourBidMax(maxBid),
                    keyboardType: .numberPad
                )
                .frame(maxWidth: UIScreen.main.bounds.width * 0.8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(bidError != nil ? Color.red : .appPrimary, lineWidth: 1)
                )
                .disabled(isLoading)

                if let error = bidError {
                    Text(error)
                        .font(.kadiBodySmall)
                        .foregroundStyle(Color.red)
                        .padding(.top, 4)
                }
            }
        }
    }
}

private struct BidButtonsBlock: View {
    @Binding var customBid: String
    @Binding var bidError: String?
    let currentUserId: String
    let bidWinner: String
    let currentBid: Int
    let maxBid: Int
    let isLoading: Bool
    let onBid: (Int) -> Void
    let onPass: () -> Void

    var body: some View {
        HStack(spacing: 15) {
            if bidWinner != currentUserId {
                BaseButton(
                    text: AppStrings.pass,
                    backgroundColor: .appBackground,
                    textColor: .appPrimary,
                    isLoading: isLoading,
                    onButtonClicked: onPass
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(.appPrimary, lineWidth: 1)
                )
                .frame(maxWidth: .infinity)
            }

            BaseButton(
                text: AppStrings.placeBid,
                backgroundColor: .appPrimary,
                isLoading: isLoading,
                onButtonClicked: validateAndBid
            )
            .frame(maxWidth: .infinity)
        }
    }

    private func validateAndBid() {
        guard let amount = Int(customBid) else {
            bidError = AppStrings.pleaseEnterValidBid
            return
        }

        let error: String?
        if amount <= 0 {
            error = AppStrings.pleaseEnterValidBid
        } else if (bidWinner.isEmpty && amount < currentBid)
            || (!bidWinner.isEmpty && amount <= currentBid)
        {
            error = AppStrings.bidMustBeHigherThan(currentBid)
        } else if amount % 5 != 0 {
            error = AppStrings.bidMustBeMultipleOf5
        } else if currentUserId == bidWinner {
            error = AppStrings.cannotBidAgain
        } else if amount > maxBid {
            error = AppStrings.bidCannotExceed(maxBid)
        } else {
            error = nil
        }

        bidError = error
        if error == nil {
            onBid(amount)
            customBid = ""
        }
    }
}

private struct BiddingStatusHeader: View {
    let participants: [User]
    let activeBidders: [String]

    @State private var animatedProgress: Double = 0

    private var progress: Double {
        guard participants.count > 0 else { return 0 }
        let passed = participants.count - activeBidders.count
        return Double(passed) / Double(participants.count)
    }

    private var statusText: String {
        let remaining = activeBidders.count
        let total = participants.count
        let remainingNames =
            participants
            .filter { activeBidders.contains($0.userId) }
            .map { $0.username }

        if remaining == 0 { return "Bidding finished" }
        if remaining <= 3 { return "Waiting for: \(remainingNames.joined(separator: ", "))" }
        return AppStrings.playersRemaining(remaining, total)
    }

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(.appPrimary)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(.appSecondary)
                        .frame(width: geo.size.width * animatedProgress)
                }
            }
            .frame(height: 6)

            Text(statusText)
                .font(.kadiLabelMedium)
                .foregroundStyle(.appPrimary)
                .multilineTextAlignment(.center)
        }
        .onAppear { withAnimation(.easeInOut(duration: 0.5)) { animatedProgress = progress } }
        .onChange(of: progress) { _, newVal in
            withAnimation(.easeInOut(duration: 0.5)) { animatedProgress = newVal }
        }
    }
}

private struct FriendInfo: View {
    let baseFriends: Int
    let isBonusFriendThresholdVisible: Bool
    let bonusFriendThreshold: Int

    var body: some View {
        VStack(spacing: 5) {
            Text(AppStrings.friendsCount(baseFriends))
                .font(.kadiLabelMedium)
                .foregroundStyle(.appPrimary)

            if isBonusFriendThresholdVisible {
                Text(AppStrings.bonusFriendThreshold(bonusFriendThreshold))
                    .font(.kadiLabelMedium)
                    .foregroundStyle(.appPrimary)
            }
        }
    }
}
