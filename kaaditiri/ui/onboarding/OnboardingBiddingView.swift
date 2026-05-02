import SwiftUI

struct OnboardingBiddingView: View {

    var onNext: () -> Void
    var onSkip: () -> Void

    @State private var bid: Int = 125
    @State private var animatedBid: Int = 125

    var body: some View {
        ZStack {
            Color(.appPrimary).ignoresSafeArea()

            VStack(spacing: 16) {

                Text(AppStrings.onboardingBiddingScreenTitle)
                    .font(.kadiHeadlineMedium)
                    .foregroundStyle(.appOnPrimary)

                Text(AppStrings.onboardingBiddingScreenSubtitle)
                    .font(.kadiLabelMedium)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)

                Spacer()

                Text("\(animatedBid)")
                    .font(.kadiDisplay)
                    .foregroundStyle(.appOnPrimary)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.5), value: animatedBid)

                Spacer()

                OnPrimarySolidButton(text: AppStrings.next, onButtonClicked: onNext)

                OnPrimaryStrokeButton(text: AppStrings.skip, onButtonClicked: onSkip)
            }
            .padding(16)
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(1500))
                bid += 5
                if bid > 150 { bid = 125 }
                withAnimation(.easeInOut(duration: 0.5)) {
                    animatedBid = bid
                }
            }
        }
    }
}
