import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            Color(.appPrimary)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                Image(.app)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 24))

                Text(AppStrings.appName)
                    .font(.title.bold())
                    .foregroundStyle(.white)
            }
        }
    }
}
