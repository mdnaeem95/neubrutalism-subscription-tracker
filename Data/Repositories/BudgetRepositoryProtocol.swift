import Foundation

@MainActor
protocol BudgetRepositoryProtocol {
    func fetch() throws -> BudgetLimit?
    func save(_ budget: BudgetLimit) throws
    func delete(_ budget: BudgetLimit) throws
}
