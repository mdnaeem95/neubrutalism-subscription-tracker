import Foundation

extension Notification.Name {
    static let subscriptionAdded = Notification.Name("subscriptionAdded")
    static let subscriptionUpdated = Notification.Name("subscriptionUpdated")
    static let subscriptionDeleted = Notification.Name("subscriptionDeleted")
    static let budgetExceeded = Notification.Name("budgetExceeded")
    static let proStatusChanged = Notification.Name("proStatusChanged")
}
