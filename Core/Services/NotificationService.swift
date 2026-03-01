import UserNotifications
import Foundation

@MainActor
final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func scheduleRenewalReminder(for subscription: Subscription) async {
        guard subscription.isReminderEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = "Renewal Coming Up"
        content.body = "\(subscription.name) renews in \(subscription.reminderDaysBefore) days — \(subscription.formattedAmount)"
        content.sound = .default
        content.categoryIdentifier = "RENEWAL_REMINDER"
        content.userInfo = ["subscriptionID": subscription.id.uuidString]

        guard let reminderDate = Calendar.current.date(
            byAdding: .day,
            value: -subscription.reminderDaysBefore,
            to: subscription.nextRenewalDate
        ) else { return }

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: reminderDate
        )

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: "renewal-\(subscription.id.uuidString)",
            content: content,
            trigger: trigger
        )

        try? await UNUserNotificationCenter.current().add(request)
    }

    func cancelReminder(for subscription: Subscription) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(
                withIdentifiers: ["renewal-\(subscription.id.uuidString)"]
            )
    }

    func rescheduleAllReminders(subscriptions: [Subscription]) async {
        let renewalIdentifiers = subscriptions.map { "renewal-\($0.id.uuidString)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: renewalIdentifiers)
        for subscription in subscriptions where subscription.status == .active || subscription.status == .trial {
            await scheduleRenewalReminder(for: subscription)
        }
    }

    // MARK: - Retention Notifications

    func scheduleMonthlySummary(activeCount: Int, monthlyTotal: Decimal) async {
        let content = UNMutableNotificationContent()
        content.title = "Monthly Recap"
        let monthName = Date.now.formatted(.dateTime.month(.wide))
        let formatted = CurrencyFormatter.shared.string(from: monthlyTotal)
        content.body = "\(monthName) recap: \(activeCount) active sub\(activeCount == 1 ? "" : "s"), \(formatted)/mo"
        content.sound = .default

        var components = DateComponents()
        components.day = 1
        components.hour = 9
        components.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: AppConstants.NotificationIdentifiers.monthlySummary,
            content: content,
            trigger: trigger
        )
        try? await UNUserNotificationCenter.current().add(request)
    }

    func scheduleWeeklyDigest(renewalCount: Int, totalDue: Decimal) async {
        let content = UNMutableNotificationContent()
        content.title = "Weekly Digest"
        let formatted = CurrencyFormatter.shared.string(from: totalDue)
        content.body = "This week: \(renewalCount) renewal\(renewalCount == 1 ? "" : "s"), \(formatted) due"
        content.sound = .default

        var components = DateComponents()
        components.weekday = 2 // Monday
        components.hour = 9
        components.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: AppConstants.NotificationIdentifiers.weeklyDigest,
            content: content,
            trigger: trigger
        )
        try? await UNUserNotificationCenter.current().add(request)
    }

    func updateBadgeCount(upcomingCount: Int) async {
        try? await UNUserNotificationCenter.current().setBadgeCount(upcomingCount)
    }

    func refreshRetentionNotifications(using repository: SubscriptionRepositoryProtocol) async {
        do {
            let active = try repository.fetchActive()
            let upcoming = try repository.fetchUpcoming(days: 7)

            let monthlyTotal = active.reduce(Decimal.zero) { $0 + $1.monthlyAmount }

            await scheduleMonthlySummary(activeCount: active.count, monthlyTotal: monthlyTotal)
            await scheduleWeeklyDigest(renewalCount: upcoming.count, totalDue: upcoming.reduce(Decimal.zero) { $0 + $1.amount })
            await updateBadgeCount(upcomingCount: upcoming.count)
        } catch {
            // Data fetch failed; skip refresh silently
        }
    }
}
