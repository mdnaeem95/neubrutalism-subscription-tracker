import Foundation
import RevenueCat

@Observable
@MainActor
final class EntitlementService {
    static let shared = EntitlementService()

    #if DEBUG
    var debugOverridePro: Bool? = nil
    #endif

    var isPro: Bool {
        get {
            #if DEBUG
            if let override = debugOverridePro { return override }
            #endif
            return _isPro
        }
        set { _isPro = newValue }
    }
    private var _isPro: Bool = false
    private(set) var activeSubscription: String? = nil
    private(set) var offerings: Offerings? = nil

    private init() {
        Task { await refreshStatus() }
    }

    func refreshStatus() async {
        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            isPro = customerInfo.entitlements[AppConstants.RevenueCat.entitlementID]?.isActive == true
            activeSubscription = customerInfo.entitlements[AppConstants.RevenueCat.entitlementID]?.productIdentifier
        } catch {
            // Fail silently — maintain last known state
        }
    }

    func loadOfferings() async {
        do {
            offerings = try await Purchases.shared.offerings()
        } catch {
            // Fail silently
        }
    }

    func purchase(_ package: Package) async throws -> Bool {
        let result = try await Purchases.shared.purchase(package: package)
        isPro = result.customerInfo.entitlements[AppConstants.RevenueCat.entitlementID]?.isActive == true
        return isPro
    }

    func restorePurchases() async throws -> Bool {
        let customerInfo = try await Purchases.shared.restorePurchases()
        isPro = customerInfo.entitlements[AppConstants.RevenueCat.entitlementID]?.isActive == true
        return isPro
    }

    func canAddSubscription(currentCount: Int) -> Bool {
        isPro || currentCount < AppConstants.freeSubscriptionLimit
    }
}
