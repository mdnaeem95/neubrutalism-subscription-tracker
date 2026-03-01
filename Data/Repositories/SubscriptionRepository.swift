import SwiftData
import Foundation

@MainActor
final class SubscriptionRepository: SubscriptionRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() throws -> [Subscription] {
        let descriptor = FetchDescriptor<Subscription>(
            sortBy: [SortDescriptor(\.nextRenewalDate)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchActive() throws -> [Subscription] {
        let activeRaw = SubscriptionStatus.active.rawValue
        let trialRaw = SubscriptionStatus.trial.rawValue
        let descriptor = FetchDescriptor<Subscription>(
            predicate: #Predicate { $0.statusRaw == activeRaw || $0.statusRaw == trialRaw },
            sortBy: [SortDescriptor(\.nextRenewalDate)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchByStatus(_ status: SubscriptionStatus) throws -> [Subscription] {
        let statusRaw = status.rawValue
        let descriptor = FetchDescriptor<Subscription>(
            predicate: #Predicate { $0.statusRaw == statusRaw },
            sortBy: [SortDescriptor(\.nextRenewalDate)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchUpcoming(days: Int) throws -> [Subscription] {
        let now = Date.now
        let futureDate = Calendar.current.date(byAdding: .day, value: days, to: now)!
        let activeRaw = SubscriptionStatus.active.rawValue
        let trialRaw = SubscriptionStatus.trial.rawValue

        let descriptor = FetchDescriptor<Subscription>(
            predicate: #Predicate {
                ($0.statusRaw == activeRaw || $0.statusRaw == trialRaw) &&
                $0.nextRenewalDate >= now &&
                $0.nextRenewalDate <= futureDate
            },
            sortBy: [SortDescriptor(\.nextRenewalDate)]
        )
        return try modelContext.fetch(descriptor)
    }

    func add(_ subscription: Subscription) throws {
        modelContext.insert(subscription)
        try modelContext.save()
    }

    func delete(_ subscription: Subscription) throws {
        modelContext.delete(subscription)
        try modelContext.save()
    }

    func activeCount() throws -> Int {
        let activeRaw = SubscriptionStatus.active.rawValue
        let trialRaw = SubscriptionStatus.trial.rawValue
        let descriptor = FetchDescriptor<Subscription>(
            predicate: #Predicate { $0.statusRaw == activeRaw || $0.statusRaw == trialRaw }
        )
        return try modelContext.fetchCount(descriptor)
    }
}
