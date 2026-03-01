import Foundation

@Observable
@MainActor
final class AdService {
    static let shared = AdService()

    private init() {}

    var bannerAdUnitID: String {
        AppConstants.AdMob.bannerAdUnitID
    }

    var shouldShowAds: Bool {
        !EntitlementService.shared.isPro
    }
}
