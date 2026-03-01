import Foundation

extension Decimal {
    func formatted() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.currencySymbol = "$"
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: self as NSDecimalNumber) ?? "$0.00"
    }

    func monthlyEquivalent(for cycle: BillingCycle) -> Decimal {
        self * cycle.monthlyEquivalent
    }

    func annualEquivalent(for cycle: BillingCycle) -> Decimal {
        monthlyEquivalent(for: cycle) * 12
    }
}
