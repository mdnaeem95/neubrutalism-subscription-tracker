import SwiftUI
import SwiftData

@Observable
@MainActor
final class CalendarViewModel {
    private let subscriptionRepo: SubscriptionRepositoryProtocol

    var currentMonth: Date = .now
    var selectedDate: Date? = nil
    var activeSubscriptions: [Subscription] = []

    var currentMonthTitle: String {
        currentMonth.monthYearFormatted
    }

    var daysInMonth: [CalendarDay] {
        let calendar = Calendar.current
        let startOfMonth = currentMonth.startOfMonth

        // Day of week for the 1st (0=Sunday...6=Saturday)
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        let leadingBlanks = firstWeekday - calendar.firstWeekday
        let adjustedBlanks = leadingBlanks < 0 ? leadingBlanks + 7 : leadingBlanks

        let totalDays = DateHelper.daysInMonth(for: currentMonth)

        var days: [CalendarDay] = []

        // Leading blanks
        for _ in 0..<adjustedBlanks {
            days.append(CalendarDay(date: nil, subscriptions: []))
        }

        // Actual days
        for dayOffset in 0..<totalDays {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfMonth) else { continue }
            let subs = subscriptionsRenewing(on: date)
            days.append(CalendarDay(date: date, subscriptions: subs))
        }

        return days
    }

    var selectedDaySubscriptions: [Subscription] {
        guard let selectedDate else { return [] }
        return subscriptionsRenewing(on: selectedDate)
    }

    var monthTotal: Decimal {
        let calendar = Calendar.current
        let startOfMonth = currentMonth.startOfMonth
        guard let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) else { return 0 }

        var total: Decimal = 0
        for sub in activeSubscriptions {
            let renewals = DateHelper.renewalsInRange(
                from: sub.startDate,
                cycle: sub.billingCycle,
                rangeStart: startOfMonth,
                rangeEnd: endOfMonth
            )
            total += sub.amount * Decimal(renewals.count)
        }
        return total
    }

    init(subscriptionRepo: SubscriptionRepositoryProtocol) {
        self.subscriptionRepo = subscriptionRepo
    }

    func loadData() {
        activeSubscriptions = (try? subscriptionRepo.fetchActive()) ?? []
    }

    func goToPreviousMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: -1, to: currentMonth) ?? currentMonth
        selectedDate = nil
    }

    func goToNextMonth() {
        currentMonth = Calendar.current.date(byAdding: .month, value: 1, to: currentMonth) ?? currentMonth
        selectedDate = nil
    }

    func goToToday() {
        currentMonth = .now
        selectedDate = .now
    }

    private func subscriptionsRenewing(on date: Date) -> [Subscription] {
        let calendar = Calendar.current
        return activeSubscriptions.filter { sub in
            let renewals = DateHelper.renewalsInRange(
                from: sub.startDate,
                cycle: sub.billingCycle,
                rangeStart: calendar.startOfDay(for: date),
                rangeEnd: calendar.startOfDay(for: date).addingTimeInterval(86399)
            )
            return !renewals.isEmpty
        }
    }
}

struct CalendarDay: Identifiable {
    let id = UUID()
    let date: Date?
    let subscriptions: [Subscription]

    var isBlank: Bool { date == nil }
    var hasRenewals: Bool { !subscriptions.isEmpty }
    var dayNumber: Int { date?.dayOfMonth ?? 0 }
    var isToday: Bool { date?.isToday ?? false }

    var totalAmount: Decimal {
        subscriptions.reduce(Decimal.zero) { $0 + $1.amount }
    }
}
