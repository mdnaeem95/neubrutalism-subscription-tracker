import SwiftUI
import SwiftData

enum SubscriptionSortOption: String, CaseIterable {
    case name = "Name"
    case amountHigh = "Highest"
    case amountLow = "Lowest"
    case nextRenewal = "Renewal"
    case dateAdded = "Newest"
}

@Observable
@MainActor
final class SubscriptionListViewModel {
    private let subscriptionRepo: SubscriptionRepositoryProtocol

    var allSubscriptions: [Subscription] = []
    var searchText: String = ""
    var sortOption: SubscriptionSortOption = .nextRenewal
    var filterStatus: SubscriptionStatus? = nil

    var activeSubscriptions: [Subscription] {
        filtered.filter { $0.status == .active || $0.status == .trial }
    }

    var inactiveSubscriptions: [Subscription] {
        filtered.filter { $0.status == .cancelled || $0.status == .paused || $0.status == .expired }
    }

    private var filtered: [Subscription] {
        var result = allSubscriptions

        if !searchText.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }

        if let filterStatus {
            result = result.filter { $0.status == filterStatus }
        }

        switch sortOption {
        case .name:
            result.sort { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .amountHigh:
            result.sort { $0.monthlyAmount > $1.monthlyAmount }
        case .amountLow:
            result.sort { $0.monthlyAmount < $1.monthlyAmount }
        case .nextRenewal:
            result.sort { $0.nextRenewalDate < $1.nextRenewalDate }
        case .dateAdded:
            result.sort { $0.createdAt > $1.createdAt }
        }

        return result
    }

    init(subscriptionRepo: SubscriptionRepositoryProtocol) {
        self.subscriptionRepo = subscriptionRepo
    }

    func loadData() {
        allSubscriptions = (try? subscriptionRepo.fetchAll()) ?? []
    }

    func delete(_ subscription: Subscription) {
        try? subscriptionRepo.delete(subscription)
        loadData()
        Task {
            await NotificationService.shared.refreshRetentionNotifications(using: subscriptionRepo)
        }
    }

    func markCancelled(_ subscription: Subscription) {
        subscription.status = .cancelled
        subscription.cancellationDate = .now
        subscription.updatedAt = .now
        loadData()
        Task {
            await NotificationService.shared.refreshRetentionNotifications(using: subscriptionRepo)
        }
    }
}
