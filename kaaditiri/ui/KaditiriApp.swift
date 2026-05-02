import SwiftUI
import FirebaseCore
import FirebaseCrashlytics
import GoogleMobileAds

@main
struct KadiTiriApp: App {

    @Environment(\.scenePhase) private var scenePhase

    // MARK: -
    // MARK: - Initializer

    init() {
        configureFirebase()
        configureAdMob()
    }

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .appTheme()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                AdProvider.shared.destroy()
            }
        }
    }

    // MARK: -
    // MARK: - Private functions

    private func configureFirebase() {
        FirebaseApp.configure()
        #if DEBUG
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(false)
        #else
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(true)
        #endif
    }

    private func configureAdMob() {
        MobileAds.shared.start(completionHandler: nil)
    }
}
