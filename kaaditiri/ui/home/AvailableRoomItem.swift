import SwiftUI

struct AvailableRoomItem: View {

    var currentUser: User? = nil
    var defaultBackground: Color = .appOnPrimary.opacity(0.75)
    let room: GameUiState
    var onJoin: () -> Void

    private var didWon: Bool? {
        guard room.state == RoomState.result.rawValue else { return nil }
        let biddingPlayers = room.getBiddingTeamPlayers()
        let didBidderTeamWin = biddingPlayers.reduce(0) { $0 + $1.score } >= room.currentBid
        guard let user = currentUser else { return nil }
        let isInBidderTeam = biddingPlayers.contains { $0.user.userId == user.userId }
        return isInBidderTeam == didBidderTeamWin
    }

    private var textColor: Color {
        didWon != nil ? .appOnPrimary : .appPrimary
    }

    private var cardBackground: Color {
        guard let won = didWon else { return defaultBackground }
        return (won ? Color.wonRoomBackground : .lostRoomBackground).opacity(0.75)
    }

    var body: some View {
        Button(action: onJoin) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(AppStrings.roomAndCode(room.roomCode))
                        .font(.kadiTitleMedium)
                        .fontWeight(.bold)
                        .foregroundStyle(textColor)

                    Text(AppStrings.hostAndName(room.getHostname()))
                        .font(.kadiBodyMedium)
                        .foregroundStyle(textColor)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .foregroundStyle(didWon != nil ? .appOnPrimary : .appPrimary)
                            .imageScale(.small)

                        Text("\(room.participants.count)")
                            .font(.kadiTitleMedium)
                            .fontWeight(.bold)
                            .foregroundStyle(textColor)
                    }

                    Text(
                        didWon == nil
                            ? room.roomStateForJoinedRoom
                            : ("\(room.scores[currentUser?.userId ?? ""] ?? 0)")
                    )
                    .font(.kadiBodyMedium)
                    .foregroundStyle(textColor)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

//#Preview {
//    AvailableRoomItem(
//        currentUser: nil,
//        room: GameUiState(
//            roomCode: "Test1", host: "User",
//            participants: [User(userId: "User", username: "User", profilePicture: 1)],
//            state: RoomState.waiting.rawValue)
//    ) {}
//}
