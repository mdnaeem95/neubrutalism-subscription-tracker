import Foundation

@MainActor
protocol SubscriptionRepositoryProtocol {
    func fetchAll() throws -> [Subscription]
    func fetchActive() throws -> [Subscription]
    func fetchByStatus(_ status: SubscriptionStatus) throws -> [Subscription]
    func fetchUpcoming(days: Int) throws -> [Subscription]
    func add(_ subscription: Subscription) throws
    func delete(_ subscription: Subscription) throws
    func activeCount() throws -> Int
}
