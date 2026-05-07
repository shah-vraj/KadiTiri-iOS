import Factory
import SwiftUI

@MainActor
struct AppRootView: View {

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @StateObject private var mainViewModel = Container.shared.mainViewModel()
    @StateObject private var profileViewModel = Container.shared.profileViewModel()
    @StateObject private var authViewModel = Container.shared.authViewModel()
    @StateObject private var keyboardObserver = KeyboardObserver()
    @State private var path: [Route] = []
    @State private var rootRoute: Route = .splash
    @State private var updateAlertData: AlertDialogData? = nil

    var body: some View {
        NavigationStack(
            path: Binding(
                get: { path },
                set: { path = $0 }
            )
        ) {
            screenView(for: rootRoute)
                .navigationDestination(for: Route.self) { route in
                    screenView(for: route)
                }
        }
        .environmentObject(keyboardObserver)
        .baseConfirmationDialog(data: $updateAlertData)
        .handleToast(viewModel: authViewModel)
        .onChange(of: mainViewModel.uiState.state) { _, state in
            guard scenePhase == .active else { return }
            handleGameState(state)
        }
        .onChange(of: mainViewModel.startDestination) { _, dest in
            applyStartDestination(dest)
        }
        .onAppear {
            applyStartDestination(mainViewModel.startDestination)
        }
        .onChange(of: mainViewModel.availableUpdateVersion) { _, version in
            guard let version, let appStoreURL = mainViewModel.appStoreURL else { return }
            guard updateAlertData == nil else { return }
            updateAlertData = AlertDialogData.make(
                for: .updateAvailable(version: version) {
                    if let url = URL(string: appStoreURL) {
                        openURL(url)
                    }
                }
            )
        }
    }

    @ViewBuilder
    private func screenView(for route: Route) -> some View {
        switch route {

        case .splash:
            SplashView()

        case .internetNotAvailable:
            InternetNotAvailableView { exit(0) }

        // MARK: -
        // MARK: - Onboarding

        case .onboardingWelcome:
            OnboardingView(
                onNext: { push(.onboardingPoints) },
                onSkip: { skipOnboarding() }
            )
            .navigationBarBackButtonHidden(true)

        case .onboardingPoints:
            OnboardingPointsView(
                onNext: { push(.onboardingBidding) },
                onSkip: { skipOnboarding() }
            )
            .navigationBarBackButtonHidden(true)

        case .onboardingBidding:
            OnboardingBiddingView(
                onNext: { push(.onboardingBidWinner) },
                onSkip: { skipOnboarding() }
            )
            .navigationBarBackButtonHidden(true)

        case .onboardingBidWinner:
            OnboardingBidWinnerView(
                onNext: { push(.onboardingPlayRound) },
                onSkip: { skipOnboarding() }
            )
            .navigationBarBackButtonHidden(true)

        case .onboardingPlayRound:
            OnboardingPlayRoundView(
                onNext: { push(.onboardingWinCondition) },
                onSkip: { skipOnboarding() }
            )
            .navigationBarBackButtonHidden(true)

        case .onboardingWinCondition:
            OnboardingWinConditionView(onFinish: { skipOnboarding() })
                .navigationBarBackButtonHidden(true)

        // MARK: -
        // MARK: - Auth

        case .auth:
            AuthView(viewModel: authViewModel)
                .navigationBarBackButtonHidden(true)

        // MARK: -
        // MARK: - Application

        case .home:
            HomeView(
                viewModel: mainViewModel,
                profileViewModel: profileViewModel,
                onHowToPlayClick: { push(.onboardingWelcome) },
                onLogout: {
                    replaceStack(root: .auth)
                }
            )
            .navigationBarBackButtonHidden(true)

        case .waiting:
            WaitingView(viewModel: mainViewModel) {
                if !path.isEmpty { path.removeLast() }
            }
            .navigationBarBackButtonHidden(true)

        case .game:
            GameView(viewModel: mainViewModel, myScore: mainViewModel.getCurrentUserScore())
                .navigationBarBackButtonHidden(true)

        case .results:
            ResultsView(viewModel: mainViewModel) {
                popToHome()
            }
            .navigationBarBackButtonHidden(true)
        }
    }

    // MARK: -
    // MARK: - Private functions

    private func handleGameState(_ state: String) {
        switch state {
        case RoomState.notReady.rawValue:
            if !path.isEmpty { popToHome() }

        case RoomState.waiting.rawValue:
            guard currentRoute() != .waiting else { return }
            popToHome()
            push(.waiting)

        case RoomState.bidding.rawValue,
            RoomState.voting.rawValue,
            RoomState.trumpSelection.rawValue,
            RoomState.playing.rawValue:
            guard currentRoute() != .game else { return }
            popToHome()
            push(.game)

        case RoomState.result.rawValue:
            guard currentRoute() != .results else { return }
            push(.results)

        default: break
        }
    }

    private func applyStartDestination(_ destination: AppDestination) {
        switch destination {
        case .splash: break
        case .internetNotAvailable: replaceStack(root: .internetNotAvailable)
        case .onboarding: replaceStack(root: .onboardingWelcome)
        case .auth: replaceStack(root: .auth)
        case .home: replaceStack(root: .home)
        }
    }

    private func skipOnboarding() {
        if mainViewModel.isShowingOnboardingFromProfile {
            mainViewModel.setIsShowingOnboardingFromProfile(false)
            popToHome()
        } else {
            mainViewModel.onOnboardingCompleted()
            replaceStack(root: .auth)
        }
    }

    // MARK: -
    // MARK: - Navigation helpers

    private func push(_ route: Route) {
        path.append(route)
    }

    private func replaceStack(root: Route) {
        path.removeAll()
        rootRoute = root
    }

    private func popToHome() {
        if let homeIndex = path.lastIndex(of: .home) {
            path.removeSubrange((homeIndex + 1)...)
        } else {
            path.removeAll()
        }
    }

    private func currentRoute() -> Route {
        path.last ?? rootRoute
    }
}
