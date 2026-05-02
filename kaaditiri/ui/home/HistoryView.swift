import SwiftUI

struct HistoryView: View {

    var currentUser: User
    var joinedRooms: [GameUiState]
    var onJoinRoom: (String) -> Void

    private var groupedRooms: [(date: String, rooms: [GameUiState])] {
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "MMMM dd, yyyy"

        var groups: [String: [GameUiState]] = [:]
        for room in joinedRooms {
            let date = RoomDto.parseCreatedAt(room.createdAt) ?? Date.distantPast
            let key = displayFormatter.string(from: date)
            groups[key, default: []].append(room)
        }

        return
            groups
            .sorted { lhs, rhs in
                let lDate = displayFormatter.date(from: lhs.key) ?? .distantPast
                let rDate = displayFormatter.date(from: rhs.key) ?? .distantPast
                return lDate > rDate
            }
            .map { (date: $0.key, rooms: $0.value) }
    }

    var body: some View {
        ZStack {
            Color(.appPrimary).ignoresSafeArea()

            VStack(alignment: .leading, spacing: 5) {

                Text(AppStrings.history)
                    .font(.kadiHeadlineMedium)
                    .foregroundStyle(.appOnPrimary)
                    .frame(maxWidth: .infinity, alignment: .center)

                if joinedRooms.isEmpty {
                    Text(AppStrings.noRoomsJoined)
                        .font(.kadiBodyMedium)
                        .foregroundStyle(.appOnPrimary.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 16)

                    Spacer()
                } else {
                    List {
                        ForEach(groupedRooms, id: \.date) { group in
                            Section(header: sectionHeader(group.date)) {
                                ForEach(group.rooms, id: \.roomCode) { room in
                                    AvailableRoomItem(currentUser: currentUser, room: room) {
                                        onJoinRoom(room.roomCode)
                                    }
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(
                                        EdgeInsets(top: 0, leading: 0, bottom: 15, trailing: 0)
                                    )
                                }
                            }
                            .id(UUID())
                        }
                    }
                    .id(UUID())
                    .listStyle(.plain)
                    .listSectionSpacing(0)
                    .scrollContentBackground(.hidden)
                    .scrollBounceBehavior(.basedOnSize)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(16)
    }

    private func sectionHeader(_ dateString: String) -> some View {
        Text(dateString)
            .font(.kadiTitleMedium)
            .foregroundStyle(.appOnPrimary)
    }
}

//#Preview {
//    HistoryView(currentUser: User(userId: "User", username: "User", profilePicture: 1), joinedRooms: [
//        GameUiState(roomCode: "Test1", host: "User", participants: [User(userId: "User", username: "User", profilePicture: 1)], state: RoomState.bidding.rawValue),
//        GameUiState(roomCode: "Test2", host: "User", participants: [User(userId: "User", username: "User", profilePicture: 1)], state: RoomState.playing.rawValue),
//        GameUiState(roomCode: "Test3", host: "User", participants: [User(userId: "User", username: "User", profilePicture: 1)], state: RoomState.result.rawValue, winningCards: ["User": [Card(suit: .spades, rank: .three)]], bidWinner: "User"),
//        GameUiState(roomCode: "Test4", host: "User", participants: [User(userId: "User", username: "User", profilePicture: 1)], state: RoomState.result.rawValue)
//    ]) { _ in }
//}
