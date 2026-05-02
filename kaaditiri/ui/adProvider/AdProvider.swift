import GoogleMobileAds
import SwiftUI

final class AdProvider {

    static let shared = AdProvider()
    private init() {}

    private let bannerHeight: CGFloat = 60
    private let adUnitId: String = "ca-app-pub-8992410147925175/7183457260"
    // Test-AD
//    private let adUnitId: String = "ca-app-pub-3940256099942544/9214589741"

    private var bannerView: BannerView?
    private var activeAdComposables = 0

    fileprivate func bannerSize() -> AdSize {
        if UIScreen.main.bounds.width > UIScreen.main.bounds.height {
            return fullWidthLandscape(height: bannerHeight)
        }
        return fullWidthPortrait(height: bannerHeight)
    }

    func getBannerView() -> BannerView {
        if let existing = bannerView { return existing }
        let banner = BannerView()
        banner.adUnitID = adUnitId
        banner.adSize = bannerSize()
        banner.load(Request())
        bannerView = banner
        return banner
    }

    func onAdComposed() {
        activeAdComposables += 1
        if activeAdComposables > 0 {
            bannerView?.isHidden = false
        }
    }

    func onAdDisposed() {
        activeAdComposables = max(0, activeAdComposables - 1)
        if activeAdComposables <= 0 {
            bannerView?.isHidden = true
        }
    }

    func destroy() {
        bannerView?.removeFromSuperview()
        bannerView = nil
        activeAdComposables = 0
    }
}

// MARK: -
// MARK: - TopBannerAd

struct TopBannerAd: View {

    @Environment(\.scenePhase) private var scenePhase
    
    private var bannerHeight: CGFloat {
        AdProvider.shared.bannerSize().size.height
    }

    var body: some View {
        BannerAdView()
            .frame(maxWidth: .infinity)
            .frame(height: bannerHeight)
            .onChange(of: scenePhase) { _, phase in
                switch phase {
                case .active: AdProvider.shared.onAdComposed()
                case .inactive: AdProvider.shared.onAdDisposed()
                default: break
                }
            }
            .onAppear { AdProvider.shared.onAdComposed() }
            .onDisappear { AdProvider.shared.onAdDisposed() }
    }
}

// MARK: -
// MARK: - BannerAdView

private struct BannerAdView: UIViewRepresentable {

    func makeUIView(context: Context) -> BannerView {
        let banner = AdProvider.shared.getBannerView()
        banner.removeFromSuperview()
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {}
}
