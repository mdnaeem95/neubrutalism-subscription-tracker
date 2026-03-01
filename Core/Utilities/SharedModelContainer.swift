import SwiftData
import Foundation

enum SharedModelContainer {
    static func create() throws -> ModelContainer {
        let schema = Schema([
            Subscription.self,
            Category.self,
            PaymentHistory.self,
            BudgetLimit.self
        ])

        let config: ModelConfiguration

        if let groupURL = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: AppConstants.AppGroup.identifier) {
            let url = groupURL.appending(path: "Subtrackr.sqlite")
            config = ModelConfiguration("Subtrackr", schema: schema, url: url)
        } else {
            // Fallback for simulator without entitlements
            config = ModelConfiguration("Subtrackr", schema: schema)
        }

        return try ModelContainer(for: schema, configurations: [config])
    }
}
