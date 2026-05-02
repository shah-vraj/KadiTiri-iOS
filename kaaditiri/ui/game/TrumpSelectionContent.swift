import SwiftUI

// MARK: -
// MARK: - TrumpSelectionContent

struct TrumpSelectionContent: View {

    let uiState: GameUiState
    let currentUser: User
    let onConfirm: (Suit, [String]) -> Void
    let onError: (String) -> Void

    private var isCurrentUserBidWinner: Bool {
        uiState.bidWinner == currentUser.userId
    }

    @State private var selectedSuit: Suit = .hearts
    @State private var friends: [FriendCard] = []

    private var deckCount: Int {
        return DeckGenerator.numberOfDecks(for: uiState.participants.count)
    }

    var body: some View {
        Group {
            if !isCurrentUserBidWinner {
                Text(AppStrings.waitingForTrumpAndFriends(uiState.getBidWinnerName()))
                    .font(.kadiTitleMedium)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)
            } else {
                ScrollView {
                    VStack(alignment: .center, spacing: 0) {
                        Text(AppStrings.selectTrumpSuit)
                            .font(.kadiTitleMedium)
                            .foregroundStyle(.appPrimary)

                        SuitSelectionView(selectedSuit: $selectedSuit) { suit in
                            selectedSuit = suit
                            friends = friends.map {
                                FriendCard(suit: suit, rank: $0.rank, instance: $0.instance)
                            }
                        }
                        .padding(.top, 10)

                        Text(AppStrings.selectFriends(uiState.friendsCount))
                            .font(.kadiTitleMedium)
                            .foregroundStyle(.appPrimary)
                            .padding(.top, 16)
                            .padding(.bottom, 10)

                        ForEach(Array(friends.enumerated()), id: \.offset) { index, friendCard in
                            FriendSelectorView(
                                index: index,
                                friendCard: friendCard,
                                deckCount: deckCount
                            ) { updated in
                                friends[index] = updated
                            }
                            .padding(.bottom, 8)
                        }

                        BaseButton(
                            text: AppStrings.startGame,
                            backgroundColor: .appPrimary,
                            onButtonClicked: confirmSelection
                        )
                        .padding(.top, 8)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(.appBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(16)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { initFriends() }
        .onChange(of: uiState.friendsCount) { _, _ in initFriends() }
    }

    private func initFriends() {
        friends = (0..<uiState.friendsCount).map { _ in
            FriendCard(suit: .hearts, rank: .ace, instance: 1)
        }
    }

    private func confirmSelection() {
        let formatted = friends.map { $0.description }
        guard formatted.count == Set(formatted).count else {
            onError(AppStrings.errorDuplicateFriendCards)
            return
        }
        onConfirm(selectedSuit, formatted)
    }
}

// MARK: -
// MARK: - SuitSelectionView

private struct SuitSelectionView: View {
    @Binding var selectedSuit: Suit
    let onSelectSuit: (Suit) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(Suit.allCases, id: \.self) { suit in
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(selectedSuit == suit ? .appPrimary : Color.clear)
                        .frame(width: 60, height: 80)

                    Text(suit.symbol)
                        .font(.system(size: 36))
                        .foregroundStyle(suit.color)
                }
                .onTapGesture { onSelectSuit(suit) }
            }
        }
    }
}

// MARK: -
// MARK: - FriendSelectorView

struct FriendSelectorView: View {
    let index: Int
    let friendCard: FriendCard
    let deckCount: Int
    let onUpdate: (FriendCard) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(AppStrings.friendNth(index + 1))
                .font(.kadiBodyMedium)
                .foregroundStyle(.appOnPrimary)

            HStack(spacing: 8) {
                DropdownSelectorView(
                    items: Suit.allCases,
                    selected: friendCard.suit,
                    label: { $0.symbol },
                    foregroundColor: { $0.color }
                ) {
                    onUpdate(
                        FriendCard(suit: $0, rank: friendCard.rank, instance: friendCard.instance))
                }

                DropdownSelectorView(
                    items: Rank.allCases.reversed(),
                    selected: friendCard.rank,
                    label: { $0.shortName },
                    foregroundColor: { _ in .appOnPrimary.opacity(0.75) }
                ) {
                    onUpdate(
                        FriendCard(suit: friendCard.suit, rank: $0, instance: friendCard.instance))
                }

                if deckCount > 1 {
                    DropdownSelectorView(
                        items: Array(1...deckCount),
                        selected: friendCard.instance,
                        label: { $0.toOrdinal() },
                        foregroundColor: { _ in .appOnPrimary.opacity(0.75) }
                    ) {
                        onUpdate(
                            FriendCard(suit: friendCard.suit, rank: friendCard.rank, instance: $0))
                    }
                }
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.appPrimary)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: -
// MARK: - DropdownSelectorView

private struct DropdownSelectorView<T: Hashable>: View {
    let items: [T]
    let selected: T
    let label: (T) -> String
    let foregroundColor: (T) -> Color
    let onSelect: (T) -> Void

    var body: some View {
        Menu {
            ForEach(items, id: \.self) { item in
                Button(label(item)) { onSelect(item) }
            }
        } label: {
            HStack(spacing: 4) {
                Text(label(selected))
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(foregroundColor(selected))
                Image(systemName: "chevron.down")
                    .imageScale(.small)
                    .foregroundStyle(.appOnPrimary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.appOnPrimary.opacity(0.3), lineWidth: 0.75)
            )
        }
    }
}
