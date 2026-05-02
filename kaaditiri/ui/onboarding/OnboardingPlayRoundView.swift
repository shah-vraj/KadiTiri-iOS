import SwiftUI

struct OnboardingPlayRoundView: View {

    var onNext: () -> Void
    var onSkip: () -> Void

    @State private var isPlayRoundInfoVisible: Bool = false

    var body: some View {
        ZStack {
            Color(.appPrimary).ignoresSafeArea()

            VStack(spacing: 16) {

                Text(AppStrings.onboardingPlayRoundScreenTitle)
                    .font(.kadiHeadlineMedium)
                    .foregroundStyle(.appOnPrimary)

                Text(AppStrings.onboardingPlayRoundScreenSubtitle)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)

                RoundAnimationView(onAnimationComplete: {
                    isPlayRoundInfoVisible = true
                })
                .padding(.top, 16)

                Spacer()

                if isPlayRoundInfoVisible {
                    Text(AppStrings.onboardingPlayRoundInformation)
                        .font(.kadiBodyMedium)
                        .foregroundStyle(.appOnPrimary)
                        .multilineTextAlignment(.center)
                        .transition(.opacity)
                }

                Spacer()

                OnPrimarySolidButton(text: AppStrings.next, onButtonClicked: onNext)

                OnPrimaryStrokeButton(text: AppStrings.skip, onButtonClicked: onSkip)
            }
            .padding(16)
            .animation(.easeInOut(duration: 0.3), value: isPlayRoundInfoVisible)
        }
    }
}

private struct RoundAnimationView: View {

    let onAnimationComplete: () -> Void

    @State private var card1Visible = false
    @State private var card2Visible = false
    @State private var card3Visible = false
    @State private var card4Visible = false
    @State private var card1Offset: CGFloat = 100
    @State private var card2Offset: CGFloat = 100
    @State private var card3Offset: CGFloat = 100
    @State private var card4Offset: CGFloat = 100

    var body: some View {
        VStack(spacing: -90) {
            if card1Visible {
                PlayingCardView(card: Card(suit: .hearts, rank: .king))
                    .offset(x: card1Offset)
                    .transition(.move(edge: .trailing))
            }
            if card2Visible {
                PlayingCardView(card: Card(suit: .hearts, rank: .seven))
                    .offset(x: card2Offset)
                    .transition(.move(edge: .trailing))
            }
            if card3Visible {
                PlayingCardView(card: Card(suit: .hearts, rank: .three))
                    .offset(x: card3Offset)
                    .transition(.move(edge: .trailing))
            }
            if card4Visible {
                PlayingCardView(card: Card(suit: .diamonds, rank: .ace))
                    .offset(x: card4Offset)
                    .transition(.move(edge: .trailing))
            }
        }
        .task {
            try? await Task.sleep(for: .milliseconds(1500))
            withAnimation(.easeInOut(duration: 0.5)) {
                card1Visible = true
                card1Offset = 0
            }

            try? await Task.sleep(for: .milliseconds(1500))
            withAnimation(.easeInOut(duration: 0.5)) {
                card2Visible = true
                card2Offset = 0
            }

            try? await Task.sleep(for: .milliseconds(1500))
            withAnimation(.easeInOut(duration: 0.5)) {
                card3Visible = true
                card3Offset = 0
            }

            try? await Task.sleep(for: .milliseconds(1500))
            withAnimation(.easeInOut(duration: 0.5)) {
                card4Visible = true
                card4Offset = 0
            }

            onAnimationComplete()
        }
    }
}
