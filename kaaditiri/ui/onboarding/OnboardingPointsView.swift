import SwiftUI

struct OnboardingPointsView: View {

    var onNext: () -> Void
    var onSkip: () -> Void

    var body: some View {
        ZStack {
            Color(.appPrimary).ignoresSafeArea()

            VStack(spacing: 16) {

                Text(AppStrings.onboardingPointsScreenTitle)
                    .font(.kadiHeadlineMedium)
                    .foregroundStyle(.appOnPrimary)

                Text(AppStrings.onboardingPointsScreenSubtitle)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)

                ScrollView {
                    VStack(spacing: 16) {

                        PointRow(
                            cards: [Card(suit: .spades, rank: .three)],
                            points: 30,
                            anySuit: false
                        )

                        PointRow(
                            cards: [
                                Card(suit: .spades, rank: .ten),
                                Card(suit: .spades, rank: .jack),
                                Card(suit: .spades, rank: .queen),
                                Card(suit: .spades, rank: .king),
                                Card(suit: .spades, rank: .ace),
                            ],
                            points: 10,
                            anySuit: true
                        )

                        PointRow(
                            cards: [Card(suit: .spades, rank: .five)],
                            points: 5,
                            anySuit: true
                        )
                    }
                }
                .frame(maxHeight: UIScreen.main.bounds.height * 0.75)

                Spacer()

                OnPrimarySolidButton(text: AppStrings.next, onButtonClicked: onNext)

                OnPrimaryStrokeButton(text: AppStrings.skip, onButtonClicked: onSkip)
            }
            .padding(16)
        }
    }
}

private struct PointRow: View {

    let cards: [Card]
    let points: Int
    var anySuit: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Text(AppStrings.cardPointsTitle(point: points, postString: anySuit ? "(Any suit)" : ""))
                .font(.kadiLabelMedium)
                .fontWeight(.bold)
                .foregroundStyle(.appOnPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(cards, id: \.uniqueId) { card in
                        PlayingCardView(card: card)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
    }
}
