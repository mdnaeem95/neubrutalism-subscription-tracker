import SwiftData
import Foundation

@MainActor
final class BudgetRepository: BudgetRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetch() throws -> BudgetLimit? {
        var descriptor = FetchDescriptor<BudgetLimit>()
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }

    func save(_ budget: BudgetLimit) throws {
        modelContext.insert(budget)
        try modelContext.save()
    }

    func delete(_ budget: BudgetLimit) throws {
        modelContext.delete(budget)
        try modelContext.save()
    }
}
