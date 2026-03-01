import SwiftUI
import SwiftData

@Observable
@MainActor
final class AddSubscriptionViewModel {
    private let subscriptionRepo: SubscriptionRepositoryProtocol
    private let categoryRepo: CategoryRepositoryProtocol

    // Form fields
    var name: String = ""
    var amountText: String = ""
    var billingCycle: BillingCycle = .monthly
    var startDate: Date = .now
    var selectedCategory: Category?
    var hasTrial: Bool = false
    var trialEndDate: Date = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now
    var isAutoRenew: Bool = true
    var iconName: String = "creditcard"
    var colorHex: String = "#4D96FF"
    var notes: String = ""
    var serviceURL: String = ""
    var reminderEnabled: Bool = true
    var reminderDaysBefore: Int = 3

    // State
    var categories: [Category] = []
    var templates: [SubscriptionTemplate] = []
    var searchText: String = ""
    var showManualForm: Bool = false
    var showPaywall: Bool = false
    var nameError: String?
    var amountError: String?
    var isSaving: Bool = false
    var hitLimit: Bool = false

    var filteredTemplates: [SubscriptionTemplate] {
        if searchText.isEmpty { return templates }
        return templates.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var amount: Decimal? {
        Decimal(string: amountText)
    }

    var isValid: Bool {
        nameError == nil && amountError == nil &&
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        amount != nil && (amount ?? 0) > 0
    }

    init(subscriptionRepo: SubscriptionRepositoryProtocol, categoryRepo: CategoryRepositoryProtocol) {
        self.subscriptionRepo = subscriptionRepo
        self.categoryRepo = categoryRepo
    }

    func loadData() {
        templates = SubscriptionTemplate.loadAll()
        categories = (try? categoryRepo.fetchAll()) ?? []

        let currentCount = (try? subscriptionRepo.activeCount()) ?? 0
        hitLimit = !EntitlementService.shared.canAddSubscription(currentCount: currentCount)
    }

    func selectTemplate(_ template: SubscriptionTemplate) {
        name = template.name
        amountText = "\(template.defaultAmount)"
        billingCycle = template.billingCycle
        iconName = template.icon
        colorHex = template.color
        selectedCategory = categories.first { $0.name == template.category }
        showManualForm = true
        validateName()
        validateAmount()
    }

    func startCustomEntry() {
        resetForm()
        showManualForm = true
    }

    func validateName() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if trimmed.isEmpty {
            nameError = "Name is required"
        } else if trimmed.count > AppConstants.maxSubscriptionNameLength {
            nameError = "Name too long (max \(AppConstants.maxSubscriptionNameLength) chars)"
        } else {
            nameError = nil
        }
    }

    func validateAmount() {
        guard let amount else {
            amountError = amountText.isEmpty ? "Amount is required" : "Invalid amount"
            return
        }
        if amount <= 0 {
            amountError = "Must be greater than 0"
        } else if amount > AppConstants.maxAmount {
            amountError = "Max \(AppConstants.maxAmount.formatted())"
        } else {
            amountError = nil
        }
    }

    func save() throws -> Subscription {
        validateName()
        validateAmount()
        guard isValid, let amount else {
            throw SubscriptionError.validationFailed
        }

        let subscription = Subscription(
            name: name.trimmingCharacters(in: .whitespaces),
            amount: amount,
            billingCycle: billingCycle,
            startDate: startDate,
            category: selectedCategory,
            iconName: iconName,
            colorHex: colorHex
        )

        if hasTrial {
            subscription.trialEndDate = trialEndDate
            subscription.status = .trial
        }

        subscription.isAutoRenew = isAutoRenew
        subscription.notes = notes
        subscription.serviceURL = serviceURL
        subscription.isReminderEnabled = reminderEnabled
        subscription.reminderDaysBefore = reminderDaysBefore

        try subscriptionRepo.add(subscription)
        return subscription
    }

    private func resetForm() {
        name = ""
        amountText = ""
        billingCycle = .monthly
        startDate = .now
        selectedCategory = nil
        hasTrial = false
        trialEndDate = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now
        isAutoRenew = true
        iconName = "creditcard"
        colorHex = "#4D96FF"
        notes = ""
        serviceURL = ""
        reminderEnabled = true
        reminderDaysBefore = 3
        nameError = nil
        amountError = nil
    }
}

enum SubscriptionError: LocalizedError {
    case validationFailed
    case saveFailed

    var errorDescription: String? {
        switch self {
        case .validationFailed: "Please fix the errors above"
        case .saveFailed: "Could not save subscription"
        }
    }
}
