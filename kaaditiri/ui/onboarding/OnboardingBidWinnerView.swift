import SwiftUI

struct OnboardingBidWinnerView: View {

    var onNext: () -> Void
    var onSkip: () -> Void

    @State private var selectedSuit: Suit = .spades

    var body: some View {
        ZStack {
            Color(.appPrimary).ignoresSafeArea()

            VStack(spacing: 16) {

                Text(AppStrings.onboardingBidWinnerScreenTitle)
                    .font(.kadiHeadlineMedium)
                    .foregroundStyle(.appOnPrimary)

                Text(AppStrings.onboardingBidWinnerScreenSubtitle)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)

                Spacer()

                PlayingCardView(card: Card(suit: selectedSuit, rank: .ace))

                Spacer()

                HStack(spacing: 8) {
                    ForEach(Suit.allCases, id: \.self) { suit in
                        SuitButton(
                            suit: suit,
                            isSelected: suit == selectedSuit,
                            onTap: { selectedSuit = suit }
                        )
                    }
                }

                Spacer()

                OnPrimarySolidButton(text: AppStrings.next, onButtonClicked: onNext)

                OnPrimaryStrokeButton(text: AppStrings.skip, onButtonClicked: onSkip)
            }
            .padding(16)
        }
    }
}

private struct SuitButton: View {
    let suit: Suit
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Text(suit.symbol)
            .font(.kadiHeadlineMedium)
            .multilineTextAlignment(.center)
            .frame(width: 60, height: 60)
            .background(isSelected ? .appOnPrimary : .appPrimary)
            .clipShape(Circle())
            .overlay(Circle().stroke(.appOnPrimary, lineWidth: 1))
            .onTapGesture { onTap() }
    }
}
