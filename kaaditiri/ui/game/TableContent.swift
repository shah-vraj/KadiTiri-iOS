import SwiftUI

struct TableContent: View {

    let uiState: GameUiState
    let isMyTurn: Bool
    let currentUsername: String

    private var playedCardsMap: [String: Card] {
        Dictionary(uiState.currentGameWithPlayer.map { ($0.0, $0.1) }, uniquingKeysWith: { $1 })
    }

    private var roundPlayerOrder: [User] {
        let participants = uiState.participants
        guard !participants.isEmpty else { return [] }

        let starterId: String?
        if !uiState.currentGameWithPlayer.isEmpty {
            starterId = uiState.currentGameWithPlayer.first?.0
        } else {
            starterId = uiState.turn
        }

        guard let id = starterId,
            let startIndex = participants.firstIndex(where: { $0.userId == id })
        else { return participants }

        return Array(participants[startIndex...]) + Array(participants[..<startIndex])
    }

    private var currentGamePoints: Int {
        uiState.currentGameWithPlayer.reduce(0) { $0 + $1.1.points }
    }

    var body: some View {
        VStack(alignment: .center, spacing: 0) {
            Text(
                isMyTurn
                    ? AppStrings.yourTurn
                    : AppStrings.playersTurn(uiState.getPlayerTurnName())
            )
            .font(.kadiTitleLarge)
            .fontWeight(.bold)
            .foregroundStyle(isMyTurn ? .appTertiary : .appOnPrimary)
            .multilineTextAlignment(.center)
            .padding(.vertical, 5)

            ZStack(alignment: .topTrailing) {

                RoundedRectangle(cornerRadius: 16)
                    .fill(.tableBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(.tableBorder, lineWidth: 2)
                    )

                if roundPlayerOrder.isEmpty {
                    Text(AppStrings.tableEmpty)
                        .font(.kadiTitleMedium)
                        .foregroundStyle(Color.white.opacity(0.5))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {
                    ScrollViewReader { proxy in
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(alignment: .top, spacing: 16) {
                                ForEach(Array(roundPlayerOrder.enumerated()), id: \.element.userId)
                                { _, player in
                                    let card = playedCardsMap[player.userId]

                                    VStack(alignment: .center, spacing: 4) {
                                        Image(
                                            ProfileUiState.getImageName(for: player.profilePicture)
                                        )
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 45, height: 45)
                                        .padding(5)
                                        .clipShape(Circle())

                                        if let card {
                                            PlayingCardView(card: card, onClick: { _ in })
                                        } else {
                                            DummyCard()
                                        }

                                        Text(player.username)
                                            .font(.kadiBodyMedium)
                                            .fontWeight(.bold)
                                            .foregroundStyle(.appOnPrimary)
                                            .opacity(player.username == currentUsername ? 1.0 : 0.5)
                                    }
                                    .id(player.userId)
                                }
                            }
                            .padding(.horizontal, 24)
                            .frame(maxWidth: .infinity, alignment: .center)
                        }
                        .onChange(of: uiState.currentGameWithPlayer.count) { _, count in
                            withAnimation {
                                if count > 0,
                                    let lastPlayedUserId = uiState.currentGameWithPlayer.last?.0
                                {
                                    proxy.scrollTo(lastPlayedUserId, anchor: .center)
                                } else if let first = roundPlayerOrder.first {
                                    proxy.scrollTo(first.userId, anchor: .leading)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                if currentGamePoints > 0 {
                    Text("\(currentGamePoints)")
                        .font(.kadiLabelSmall)
                        .fontWeight(.bold)
                        .foregroundStyle(.appPrimary)
                        .padding(5)
                        .background(.appOnPrimary)
                        .clipShape(
                            UnevenRoundedRectangle(
                                topLeadingRadius: 0,
                                bottomLeadingRadius: 16,
                                bottomTrailingRadius: 0,
                                topTrailingRadius: 16
                            )
                        )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(16)
    }
}
