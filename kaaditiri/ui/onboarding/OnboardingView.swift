import SwiftUI

struct OnboardingView: View {

    var onNext: () -> Void
    var onSkip: () -> Void

    var body: some View {
        ZStack {
            Color(.appPrimary).ignoresSafeArea()

            VStack(spacing: 16) {

                Spacer()

                Image(.app)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 25))

                Text(AppStrings.onboardingTitle)
                    .font(.kadiHeadlineMedium)
                    .foregroundStyle(.appOnPrimary)
                    .padding(.top, 16)

                Text(AppStrings.onboardingSubtitle)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)

                Spacer()

                OnPrimarySolidButton(text: AppStrings.next, onButtonClicked: onNext)

                OnPrimaryStrokeButton(text: AppStrings.skip, onButtonClicked: onSkip)
            }
            .padding(16)
        }
    }
}
