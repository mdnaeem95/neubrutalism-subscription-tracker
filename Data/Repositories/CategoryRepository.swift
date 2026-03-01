import SwiftData
import Foundation

@MainActor
final class CategoryRepository: CategoryRepositoryProtocol {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() throws -> [Category] {
        let descriptor = FetchDescriptor<Category>(
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        return try modelContext.fetch(descriptor)
    }

    func add(_ category: Category) throws {
        modelContext.insert(category)
        try modelContext.save()
    }

    func delete(_ category: Category) throws {
        modelContext.delete(category)
        try modelContext.save()
    }

    func seedDefaults() throws {
        let descriptor = FetchDescriptor<Category>()
        let existingCount = try modelContext.fetchCount(descriptor)
        guard existingCount == 0 else { return }

        for (index, def) in Category.defaults.enumerated() {
            let category = Category(
                name: def.name,
                iconName: def.icon,
                colorHex: def.color,
                sortOrder: index,
                isDefault: true
            )
            modelContext.insert(category)
        }
        try modelContext.save()
    }
}
