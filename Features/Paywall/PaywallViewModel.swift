import SwiftUI
import RevenueCat

enum PricingTier {
    case monthly, annual
}

@Observable
@MainActor
final class PaywallViewModel {
    var monthlyPackage: Package? = nil
    var annualPackage: Package? = nil
    var selectedTier: PricingTier = .annual
    var isPurchasing: Bool = false
    var isRestoring: Bool = false
    var errorMessage: String? = nil
    var purchaseSuccess: Bool = false

    var monthlyPrice: String {
        monthlyPackage?.storeProduct.localizedPriceString ?? "$2.99"
    }

    var annualPrice: String {
        annualPackage?.storeProduct.localizedPriceString ?? "$19.99"
    }

    var annualMonthlyEquivalent: String {
        guard let product = annualPackage?.storeProduct else { return "$1.67" }
        let monthly = product.price / 12
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.currencySymbol = "$"
        return formatter.string(from: monthly as NSDecimalNumber) ?? "$1.67"
    }

    func loadOfferings() async {
        await EntitlementService.shared.loadOfferings()
        guard let offering = EntitlementService.shared.offerings?.current else { return }

        monthlyPackage = offering.monthly
        annualPackage = offering.annual
        selectedTier = annualPackage != nil ? .annual : .monthly
    }

    var selectedPackage: Package? {
        selectedTier == .annual ? annualPackage : monthlyPackage
    }

    func purchase() async -> Bool {
        guard let package = selectedPackage else { return false }
        isPurchasing = true
        errorMessage = nil
        defer { isPurchasing = false }

        do {
            let success = try await EntitlementService.shared.purchase(package)
            purchaseSuccess = success
            return success
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func restore() async -> Bool {
        isRestoring = true
        errorMessage = nil
        defer { isRestoring = false }

        do {
            let success = try await EntitlementService.shared.restorePurchases()
            purchaseSuccess = success
            return success
        } catch {
            errorMessage = "Could not restore purchases. Please try again."
            return false
        }
    }
}
