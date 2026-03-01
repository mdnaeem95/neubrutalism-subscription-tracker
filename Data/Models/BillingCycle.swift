import Foundation

enum BillingCycle: String, Codable, CaseIterable, Identifiable {
    case weekly
    case monthly
    case quarterly
    case biannual
    case annual

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .weekly: "Weekly"
        case .monthly: "Monthly"
        case .quarterly: "Quarterly"
        case .biannual: "Every 6 Months"
        case .annual: "Annual"
        }
    }

    var shortName: String {
        switch self {
        case .weekly: "wk"
        case .monthly: "mo"
        case .quarterly: "qtr"
        case .biannual: "6mo"
        case .annual: "yr"
        }
    }

    var monthlyEquivalent: Decimal {
        switch self {
        case .weekly: return Decimal(52) / Decimal(12)
        case .monthly: return 1
        case .quarterly: return Decimal(1) / Decimal(3)
        case .biannual: return Decimal(1) / Decimal(6)
        case .annual: return Decimal(1) / Decimal(12)
        }
    }

    func nextDate(from date: Date) -> Date {
        let calendar = Calendar.current
        switch self {
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: date)!
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: date)!
        case .quarterly:
            return calendar.date(byAdding: .month, value: 3, to: date)!
        case .biannual:
            return calendar.date(byAdding: .month, value: 6, to: date)!
        case .annual:
            return calendar.date(byAdding: .year, value: 1, to: date)!
        }
    }
}
