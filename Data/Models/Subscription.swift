import SwiftData
import Foundation

@Model
final class Subscription {
    // MARK: - Core
    var id: UUID
    var name: String
    var amount: Decimal
    var currencyCode: String

    // MARK: - Billing
    var billingCycleRaw: String
    var startDate: Date
    var nextRenewalDate: Date
    var trialEndDate: Date?
    var isAutoRenew: Bool

    // MARK: - Organization
    var category: Category?
    var notes: String
    var serviceURL: String

    // MARK: - Status
    var statusRaw: String
    var cancellationDate: Date?

    // MARK: - Display
    var iconName: String
    var colorHex: String

    // MARK: - Notification
    var reminderDaysBefore: Int
    var isReminderEnabled: Bool

    // MARK: - Metadata
    var createdAt: Date
    var updatedAt: Date

    // MARK: - Relationships
    @Relationship(deleteRule: .cascade, inverse: \PaymentHistory.subscription)
    var paymentHistory: [PaymentHistory]

    // MARK: - Computed Properties
    @Transient
    var billingCycle: BillingCycle {
        get { BillingCycle(rawValue: billingCycleRaw) ?? .monthly }
        set { billingCycleRaw = newValue.rawValue }
    }

    @Transient
    var status: SubscriptionStatus {
        get { SubscriptionStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    @Transient
    var monthlyAmount: Decimal {
        amount * billingCycle.monthlyEquivalent
    }

    @Transient
    var annualAmount: Decimal {
        monthlyAmount * 12
    }

    @Transient
    var formattedAmount: String {
        amount.formatted()
    }

    @Transient
    var formattedMonthlyAmount: String {
        monthlyAmount.formatted()
    }

    @Transient
    var isTrialExpiringSoon: Bool {
        guard let trialEndDate, status == .trial else { return false }
        return trialEndDate.isWithinDays(3)
    }

    init(
        name: String,
        amount: Decimal,
        currencyCode: String = Locale.current.currency?.identifier ?? "USD",
        billingCycle: BillingCycle = .monthly,
        startDate: Date = .now,
        category: Category? = nil,
        iconName: String = "creditcard",
        colorHex: String = "#4D96FF"
    ) {
        self.id = UUID()
        self.name = name
        self.amount = amount
        self.currencyCode = currencyCode
        self.billingCycleRaw = billingCycle.rawValue
        self.startDate = startDate
        self.nextRenewalDate = DateHelper.nextRenewalDate(from: startDate, cycle: billingCycle)
        self.trialEndDate = nil
        self.isAutoRenew = true
        self.category = category
        self.notes = ""
        self.serviceURL = ""
        self.statusRaw = SubscriptionStatus.active.rawValue
        self.cancellationDate = nil
        self.iconName = iconName
        self.colorHex = colorHex
        self.reminderDaysBefore = AppConstants.defaultReminderDaysBefore
        self.isReminderEnabled = true
        self.createdAt = .now
        self.updatedAt = .now
        self.paymentHistory = []
    }
}
