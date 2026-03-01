import Foundation

enum DateHelper {
    static func nextRenewalDate(from startDate: Date, cycle: BillingCycle) -> Date {
        var nextDate = cycle.nextDate(from: startDate)
        let now = Date.now
        while nextDate < now {
            nextDate = cycle.nextDate(from: nextDate)
        }
        return nextDate
    }

    static func renewalsInRange(
        from startDate: Date,
        cycle: BillingCycle,
        rangeStart: Date,
        rangeEnd: Date
    ) -> [Date] {
        var dates: [Date] = []
        var current = startDate

        while current < rangeStart {
            current = cycle.nextDate(from: current)
        }

        while current <= rangeEnd {
            dates.append(current)
            current = cycle.nextDate(from: current)
        }

        return dates
    }

    static func daysInMonth(for date: Date) -> Int {
        let calendar = Calendar.current
        let range = calendar.range(of: .day, in: .month, for: date)
        return range?.count ?? 30
    }

    static func allDatesInMonth(for date: Date) -> [Date] {
        let calendar = Calendar.current
        let startOfMonth = date.startOfMonth
        let numberOfDays = daysInMonth(for: date)

        return (0..<numberOfDays).compactMap { day in
            calendar.date(byAdding: .day, value: day, to: startOfMonth)
        }
    }
}
