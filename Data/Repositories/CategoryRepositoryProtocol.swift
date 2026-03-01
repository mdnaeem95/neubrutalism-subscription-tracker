import Foundation

@MainActor
protocol CategoryRepositoryProtocol {
    func fetchAll() throws -> [Category]
    func add(_ category: Category) throws
    func delete(_ category: Category) throws
    func seedDefaults() throws
}
