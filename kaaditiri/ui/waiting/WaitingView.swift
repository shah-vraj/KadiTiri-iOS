import SwiftUI

struct WaitingView: View {

    @ObservedObject var viewModel: MainViewModel
    var onPopBackStack: () -> Void

    private var isUserHost: Bool {
        viewModel.uiState.host == viewModel.user.userId
    }

    var body: some View {
        VStack(spacing: 0) {

            TopBannerAd()

            VStack(spacing: 16) {

                RoomCodeBlock(roomCode: viewModel.uiState.roomCode)

                ParticipantsListBlock(
                    participants: viewModel.uiState.participants,
                    hostId: viewModel.uiState.host,
                    currentUserId: viewModel.user.userId
                )
                .padding(.top, 10)
                .frame(maxHeight: .infinity)

                StartLeaveRoomBlock(
                    isUserHost: isUserHost,
                    canStartGame: viewModel.uiState.participants.count >= 4,
                    isLoading: viewModel.uiState.isProcessing,
                    onStartGame: { viewModel.startGame() },
                    onLeaveRoom: {
                        viewModel.leaveRoom(roomCode: viewModel.uiState.roomCode)
                        onPopBackStack()
                    }
                )
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.appPrimary.ignoresSafeArea())
        .handleToast(viewModel: viewModel)
    }
}

private struct RoomCodeBlock: View {

    let roomCode: String

    var body: some View {
        VStack(alignment: .center, spacing: 4) {
            Text(AppStrings.roomCode)
                .font(.kadiTitleLarge)
                .foregroundStyle(.appOnPrimary)

            Text(roomCode)
                .font(.kadiTitleLarge)
                .fontWeight(.bold)
                .foregroundStyle(.appOnPrimary)
                .multilineTextAlignment(.center)
        }
    }
}

private struct ParticipantsListBlock: View {

    let participants: [User]
    let hostId: String
    let currentUserId: String

    private var otherParticipants: [User] {
        participants.filter { $0.userId != hostId }
    }

    private var host: User {
        participants.first { $0.userId == hostId } ?? User()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(AppStrings.participantsCount(participants.count))
                .font(.kadiTitleMedium)
                .foregroundStyle(.appOnPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            ScrollView {
                LazyVStack(spacing: 8) {
                    ParticipantItem(
                        user: host,
                        isHost: true,
                        isMe: hostId == currentUserId
                    )

                    ForEach(otherParticipants, id: \.userId) { participant in
                        ParticipantItem(
                            user: participant,
                            isHost: false,
                            isMe: participant.userId == currentUserId
                        )
                    }
                }
                .id(UUID())
            }
            .scrollIndicators(.hidden)
        }
    }
}

struct StartLeaveRoomBlock: View {

    let isUserHost: Bool
    let canStartGame: Bool
    let isLoading: Bool
    let onStartGame: () -> Void
    let onLeaveRoom: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            if isUserHost {
                if canStartGame {
                    BaseButton(
                        text: AppStrings.startGame,
                        isLoading: isLoading,
                        onButtonClicked: onStartGame
                    )
                } else {
                    Text(AppStrings.needAtLeast4PlayersToStart)
                        .font(.kadiBodyMedium)
                        .foregroundStyle(.appOnPrimary)
                        .multilineTextAlignment(.center)
                }
            } else {
                Text(AppStrings.waitingForHostToStart)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)
            }

            BaseButton(
                text: AppStrings.leaveRoom,
                backgroundColor: .appPrimary,
                textColor: .appOnPrimary,
                isLoading: isLoading,
                onButtonClicked: onLeaveRoom
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(.appOnPrimary, lineWidth: 1)
            )
        }
    }
}

private struct ParticipantItem: View {

    let user: User
    let isHost: Bool
    let isMe: Bool

    private var cardBackground: Color {
        isMe ? .appOnPrimary : .appOnPrimary.opacity(0.65)
    }

    private var badgeText: String? {
        guard isHost || isMe else { return nil }
        if isHost && isMe { return AppStrings.hostYou }
        if isHost { return AppStrings.host }
        return AppStrings.you
    }

    var body: some View {
        HStack(spacing: 16) {
            Image(ProfileUiState.getImageName(for: user.profilePicture))
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
                .padding(5)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(user.username)
                    .font(.kadiTitleMedium)
                    .fontWeight(.semibold)
                    .foregroundStyle(.appPrimary)

                if let badge = badgeText {
                    Text(badge)
                        .font(.kadiLabelMedium)
                        .foregroundStyle(.appPrimary)
                }
            }

            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

//#Preview {
//    WaitingView(viewModel: Container.shared.mainViewModel()) { }
//}
