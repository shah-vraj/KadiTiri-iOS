import SwiftUI

struct HomeView: View {

    @ObservedObject var viewModel: MainViewModel
    @ObservedObject var profileViewModel: ProfileViewModel
    @EnvironmentObject private var keyboardObserver: KeyboardObserver
    var onHowToPlayClick: () -> Void
    var onLogout: () -> Void

    private var bottomNavigationItems: [BottomNavigationItemData] {
        [
            BottomNavigationItemData(
                type: .availableRooms,
                image: .systemImage("house.fill"),
                text: AppStrings.rooms,
                onClick: { viewModel.setCurrentHomeScreenType(.availableRooms) }
            ),
            BottomNavigationItemData(
                type: .history,
                image: .systemImage("clock.fill"),
                text: AppStrings.history,
                onClick: { viewModel.setCurrentHomeScreenType(.history) }
            ),
            BottomNavigationItemData(
                type: .profile,
                image: .systemImage("person.fill"),
                text: AppStrings.profile,
                onClick: { viewModel.setCurrentHomeScreenType(.profile) }
            ),
        ]
    }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color(.appPrimary).ignoresSafeArea()

            VStack(spacing: 0) {
                Group {
                    switch viewModel.currentHomeScreenType {
                    case .availableRooms:
                        OpenRoomsView(
                            searchQuery: viewModel.searchQuery,
                            onSearchQueryChange: { viewModel.onSearchQueryChange($0) },
                            availableRooms: viewModel.filteredAvailableRooms,
                            onJoinRoom: { roomCode in
                                viewModel.showAlertDialog(
                                    AlertDialogData.make(
                                        for: .joinRoom(
                                            roomCode: roomCode,
                                            onJoin: {
                                                viewModel.showAlertDialog(nil)
                                                viewModel.joinRoom(roomCode: roomCode)
                                            }
                                        )
                                    )
                                )
                            }
                        )

                    case .history:
                        HistoryView(
                            currentUser: viewModel.user,
                            joinedRooms: viewModel.joinedRooms,
                            onJoinRoom: { roomCode in
                                viewModel.showAlertDialog(
                                    AlertDialogData.make(
                                        for: .joinRoom(
                                            roomCode: roomCode,
                                            onJoin: {
                                                viewModel.showAlertDialog(nil)
                                                viewModel.joinRoom(roomCode: roomCode)
                                            }
                                        )
                                    )
                                )
                            }
                        )

                    case .profile:
                        ProfileView(
                            viewModel: profileViewModel,
                            onLogout: onLogout,
                            onHowToPlayClick: {
                                viewModel.setIsShowingOnboardingFromProfile(true)
                                onHowToPlayClick()
                            }
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !keyboardObserver.isVisible {
                    HomeBottomNavigationView(
                        items: bottomNavigationItems,
                        selectedType: viewModel.currentHomeScreenType
                    )
                }
            }

            if !keyboardObserver.isVisible {
                HomeFloatingActionButton(
                    isFloatingButtonExtended: viewModel.isFloatingButtonExtended,
                    isProcessing: viewModel.uiState.isProcessing,
                    onClickExpandedFloatingButton: {
                        viewModel.isFloatingButtonExtended
                            ? viewModel.createRoom()
                            : viewModel.startFloatingButtonExpandJob()
                    }
                )
                .padding(.trailing, 16)
                .padding(.bottom, 80)
            }
        }
        .dismissKeyboardOnTap()
        .handleToast(viewModel: viewModel)
        .handleAlertDialog(viewModel: viewModel)
        .onAppear { viewModel.removeCurrentRoomListener() }
        .onChange(of: viewModel.voiceName) { _, voiceName in
            viewModel.addTextToSpeechInitListener {
                viewModel.loadAvailableVoices()
                viewModel.setVoiceFromName(voiceName)
            }
        }
    }
}

//#Preview {
//    HomeView(
//        viewModel: Container.shared.mainViewModel(),
//        profileViewModel: Container.shared.profileViewModel()
//    ) {
//    } onLogout: {
//    }
//}
