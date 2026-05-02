import Foundation

enum Route {

    // MARK: -
    // MARK: - Top level flow
    
    case internetNotAvailable
    case splash
    case auth
    case home

    // MARK: -
    // MARK: Game
    
    case waiting
    case game
    case results

    // MARK: -
    // MARK: Onboarding flow
    
    case onboardingWelcome
    case onboardingPoints
    case onboardingBidding
    case onboardingBidWinner
    case onboardingPlayRound
    case onboardingWinCondition
}

extension Route: Hashable, Identifiable {
    var id: Self { self }
}
