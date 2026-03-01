import SwiftUI
import SwiftData

@Observable
@MainActor
final class HomeViewModel {
    private let subscriptionRepo: SubscriptionRepositoryProtocol

    var activeSubscriptions: [Subscription] = []
    var upcomingRenewals: [Subscription] = []
    var recentlyAdded: [Subscription] = []

    var monthlyTotal: Decimal {
        activeSubscriptions.reduce(Decimal.zero) { $0 + $1.monthlyAmount }
    }

    var annualProjection: Decimal {
        monthlyTotal * 12
    }

    var activeCount: Int {
        activeSubscriptions.count
    }

    var averageMonthly: Decimal {
        guard activeCount > 0 else { return 0 }
        return monthlyTotal / Decimal(activeCount)
    }

    var mostExpensive: Subscription? {
        activeSubscriptions.max(by: { $0.monthlyAmount < $1.monthlyAmount })
    }

    var currentMonthYear: String {
        Date.now.monthYearFormatted
    }

    init(subscriptionRepo: SubscriptionRepositoryProtocol) {
        self.subscriptionRepo = subscriptionRepo
    }

    func loadData() {
        do {
            activeSubscriptions = try subscriptionRepo.fetchActive()
            upcomingRenewals = try subscriptionRepo.fetchUpcoming(days: 7)
            recentlyAdded = Array(
                (try subscriptionRepo.fetchAll())
                    .sorted(by: { $0.createdAt > $1.createdAt })
                    .prefix(3)
            )
        } catch {
            activeSubscriptions = []
            upcomingRenewals = []
            recentlyAdded = []
        }
    }
}
