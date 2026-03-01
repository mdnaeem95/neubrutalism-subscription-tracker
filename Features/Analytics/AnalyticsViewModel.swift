import SwiftUI
import SwiftData

struct MonthlySpend: Identifiable {
    let id = UUID()
    let month: String
    let amount: Decimal
}

struct CategorySpend: Identifiable {
    let id = UUID()
    let name: String
    let amount: Decimal
    let colorHex: String
    let percentage: Double
}

@Observable
@MainActor
final class AnalyticsViewModel {
    private let subscriptionRepo: SubscriptionRepositoryProtocol

    var activeSubscriptions: [Subscription] = []

    var monthlyTotal: Decimal {
        activeSubscriptions.reduce(Decimal.zero) { $0 + $1.monthlyAmount }
    }

    var annualProjection: Decimal {
        monthlyTotal * 12
    }

    var monthlyTrend: [MonthlySpend] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"

        return (0..<6).reversed().map { monthsAgo in
            guard let month = calendar.date(byAdding: .month, value: -monthsAgo, to: .now) else {
                return MonthlySpend(month: "", amount: 0)
            }
            // Simplified: assume current subs were active in past months
            let label = formatter.string(from: month)
            return MonthlySpend(month: label, amount: monthlyTotal)
        }
    }

    var categoryBreakdown: [CategorySpend] {
        var spending: [String: (amount: Decimal, colorHex: String)] = [:]
        let total = monthlyTotal

        for sub in activeSubscriptions {
            let name = sub.category?.name ?? "Other"
            let color = sub.category?.colorHex ?? "#95A5A6"
            let existing = spending[name] ?? (amount: 0, colorHex: color)
            spending[name] = (amount: existing.amount + sub.monthlyAmount, colorHex: existing.colorHex)
        }

        return spending.map { key, value in
            CategorySpend(
                name: key,
                amount: value.amount,
                colorHex: value.colorHex,
                percentage: total > 0 ? Double(truncating: (value.amount / total * 100) as NSDecimalNumber) : 0
            )
        }
        .sorted { $0.amount > $1.amount }
    }

    var topSubscriptions: [Subscription] {
        Array(activeSubscriptions.sorted { $0.monthlyAmount > $1.monthlyAmount }.prefix(3))
    }

    var bottomSubscriptions: [Subscription] {
        Array(activeSubscriptions.sorted { $0.monthlyAmount < $1.monthlyAmount }.prefix(3))
    }

    init(subscriptionRepo: SubscriptionRepositoryProtocol) {
        self.subscriptionRepo = subscriptionRepo
    }

    func loadData() {
        activeSubscriptions = (try? subscriptionRepo.fetchActive()) ?? []
    }
}
