import RswiftResources
import SwiftUI

struct OnboardingWinConditionView: View {

    var onFinish: () -> Void

    var body: some View {
        ZStack {
            Color.appPrimary.ignoresSafeArea()

            VStack(spacing: 16) {

                Text(AppStrings.onboardingWinConditionTitle)
                    .font(.kadiHeadlineMedium)
                    .foregroundStyle(.appOnPrimary)

                Text(AppStrings.onboardingWinConditionSubtitle)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)

                Spacer()

                BidAndTeamScoreBlock(actualScore: "155", actualScoreColor: .red)

                BidAndTeamScoreBlock(actualScore: "160", actualScoreColor: .green)
                    .padding(.top, 16)

                BidAndTeamScoreBlock(actualScore: "175", actualScoreColor: .green)
                    .padding(.top, 16)

                Spacer()

                OnPrimarySolidButton(text: AppStrings.letsPlay, onButtonClicked: onFinish)
            }
            .padding(16)
        }
    }
}

// MARK: -
// MARK: - BidAndTeamScoreBlock

struct BidAndTeamScoreBlock: View {

    var actualScore: String
    var actualScoreColor: Color

    var body: some View {
        VStack(spacing: 8) {

            Text(AppStrings.onboardingWinContentBid)
                .font(.kadiTitleMedium)
                .foregroundStyle(.appOnPrimary)

            HStack(spacing: 0) {
                Text(AppStrings.bidderTeamScore)
                    .font(.kadiTitleMedium)
                    .foregroundStyle(.appOnPrimary)

                Text(actualScore)
                    .font(.kadiTitleMedium)
                    .fontWeight(.bold)
                    .foregroundStyle(actualScoreColor)
            }
        }
    }
}
