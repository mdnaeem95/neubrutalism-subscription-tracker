import SwiftData
import Foundation

@Model
final class BudgetLimit {
    var id: UUID
    var monthlyLimit: Decimal
    var currencyCode: String
    var isEnabled: Bool
    var createdAt: Date

    init(
        monthlyLimit: Decimal,
        currencyCode: String = Locale.current.currency?.identifier ?? "USD"
    ) {
        self.id = UUID()
        self.monthlyLimit = monthlyLimit
        self.currencyCode = currencyCode
        self.isEnabled = true
        self.createdAt = .now
    }
}
