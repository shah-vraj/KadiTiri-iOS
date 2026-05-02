import SwiftUI

struct OpenRoomsView: View {

    var searchQuery: String
    var onSearchQueryChange: (String) -> Void
    var availableRooms: [GameUiState]
    var onJoinRoom: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(AppStrings.openRooms)
                .font(.kadiTitleLarge)
                .foregroundStyle(.appOnPrimary)
                .frame(maxWidth: .infinity, alignment: .center)

            VStack(spacing: 10) {

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.appPrimary.opacity(0.6))

                    TextField(
                        "",
                        text: Binding(
                            get: { searchQuery },
                            set: { onSearchQueryChange($0) }
                        ),
                        prompt: Text(AppStrings.searchByRoomOrHost)
                            .foregroundStyle(.appPrimary.opacity(0.6))
                    )
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appPrimary)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.none)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(.appOnPrimary)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.bottom, 8)

                if availableRooms.isEmpty {
                    Text(AppStrings.noRoomsAvailable)
                        .font(.kadiLabelMedium)
                        .foregroundStyle(.appOnPrimary.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 16)

                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 15) {
                            ForEach(availableRooms, id: \.roomCode) { room in
                                AvailableRoomItem(defaultBackground: .appOnPrimary, room: room) {
                                    onJoinRoom(room.roomCode)
                                }
                            }
                        }
                        .id(UUID())
                    }
                    .scrollBounceBehavior(.basedOnSize)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(16)
    }
}

//#Preview {
//    OpenRoomsView(searchQuery: "", onSearchQueryChange: { _ in }, availableRooms: [
//        GameUiState(roomCode: "Test1", host: "User", participants: [User(userId: "User", username: "User", profilePicture: 1)], state: RoomState.waiting.rawValue),
//        GameUiState(roomCode: "Test2", host: "User", participants: [User(userId: "User", username: "User", profilePicture: 1)], state: RoomState.waiting.rawValue),
//        GameUiState(roomCode: "Test3", host: "User", participants: [User(userId: "User", username: "User", profilePicture: 1)], state: RoomState.waiting.rawValue),
//        GameUiState(roomCode: "Test4", host: "User", participants: [User(userId: "User", username: "User", profilePicture: 1)], state: RoomState.waiting.rawValue)
//    ]) { _ in }
//}
