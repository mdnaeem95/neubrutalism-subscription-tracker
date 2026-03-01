import SwiftUI
import GoogleMobileAds

struct BannerAdView: UIViewRepresentable {
    let adUnitID: String

    func makeUIView(context: Context) -> GADBannerView {
        let bannerView = GADBannerView(adSize: GADAdSizeBanner)
        bannerView.adUnitID = adUnitID
        bannerView.translatesAutoresizingMaskIntoConstraints = false

        if let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first,
           let rootVC = windowScene.windows.first?.rootViewController {
            bannerView.rootViewController = rootVC
        }

        bannerView.load(GADRequest())
        return bannerView
    }

    func updateUIView(_ uiView: GADBannerView, context: Context) {}
}

// MARK: - Conditional Ad Banner

struct NeuAdBanner: View {
    var body: some View {
        if AdService.shared.shouldShowAds {
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.neuText)
                    .frame(height: 2)

                BannerAdView(adUnitID: AdService.shared.bannerAdUnitID)
                    .frame(height: 50)
                    .background(Color.neuSurface)
            }
        }
    }
}
