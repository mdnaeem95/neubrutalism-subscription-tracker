import SwiftData
import Foundation

@Model
final class PaymentHistory {
    var id: UUID
    var amount: Decimal
    var currencyCode: String
    var paymentDate: Date
    var subscription: Subscription?

    init(amount: Decimal, currencyCode: String, paymentDate: Date) {
        self.id = UUID()
        self.amount = amount
        self.currencyCode = currencyCode
        self.paymentDate = paymentDate
    }
}
