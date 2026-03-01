import WidgetKit
import SwiftData
import Foundation

struct SubtrackrProvider: TimelineProvider {
    func placeholder(in context: Context) -> SubtrackrEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (SubtrackrEntry) -> Void) {
        if context.isPreview {
            completion(.placeholder)
            return
        }
        let entry = fetchEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SubtrackrEntry>) -> Void) {
        let entry = fetchEntry()
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 6, to: .now) ?? .now
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func fetchEntry() -> SubtrackrEntry {
        do {
            let container = try SharedModelContainer.create()
            let context = ModelContext(container)

            let activeRaw = SubscriptionStatus.active.rawValue
            let trialRaw = SubscriptionStatus.trial.rawValue

            var descriptor = FetchDescriptor<Subscription>(
                predicate: #Predicate<Subscription> { sub in
                    sub.statusRaw == activeRaw || sub.statusRaw == trialRaw
                },
                sortBy: [SortDescriptor(\.nextRenewalDate, order: .forward)]
            )
            descriptor.fetchLimit = 5

            let subscriptions = try context.fetch(descriptor)

            let monthlyTotal = subscriptions.reduce(Decimal.zero) { total, sub in
                let cycle = BillingCycle(rawValue: sub.billingCycleRaw) ?? .monthly
                return total + sub.amount * cycle.monthlyEquivalent
            }

            let renewals = subscriptions.prefix(3).map { sub in
                RenewalItem(
                    name: sub.name,
                    amount: sub.amount,
                    iconName: sub.iconName,
                    colorHex: sub.colorHex,
                    daysUntil: sub.nextRenewalDate.daysUntil
                )
            }

            return SubtrackrEntry(
                date: .now,
                monthlyTotal: monthlyTotal,
                upcomingRenewals: Array(renewals)
            )
        } catch {
            return SubtrackrEntry(
                date: .now,
                monthlyTotal: 0,
                upcomingRenewals: []
            )
        }
    }
}
