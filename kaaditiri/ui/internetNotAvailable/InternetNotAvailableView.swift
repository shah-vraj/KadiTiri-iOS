import SwiftUI

struct InternetNotAvailableView: View {

    var onExitClicked: () -> Void

    var body: some View {
        ZStack {
            Color.appPrimary.ignoresSafeArea()

            VStack(spacing: 12) {
                Image(systemName: "wifi.slash")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundStyle(.appOnPrimary)

                Text(AppStrings.noInternetTitle)
                    .font(.kadiHeadlineMedium)
                    .fontWeight(.bold)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 12)

                Text(AppStrings.noInternetDescription)
                    .font(.kadiBodyMedium)
                    .foregroundStyle(.appOnPrimary)
                    .multilineTextAlignment(.center)

                BaseButton(
                    text: AppStrings.exitButton,
                    onButtonClicked: onExitClicked
                )
                .padding(.top, 24)
            }
            .padding(16)
        }
    }
}

#Preview {
    InternetNotAvailableView(onExitClicked: {})
}
