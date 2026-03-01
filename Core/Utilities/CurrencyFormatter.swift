import Foundation

struct CurrencyFormatter {
    static let shared = CurrencyFormatter()

    private let formatter: NumberFormatter

    init() {
        formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.currencySymbol = "$"
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
    }

    func string(from amount: Decimal) -> String {
        formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }

    static func accessibilityString(from amount: Decimal) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currencyPlural
        f.locale = Locale.current
        return f.string(from: amount as NSDecimalNumber) ?? "zero dollars"
    }
}
