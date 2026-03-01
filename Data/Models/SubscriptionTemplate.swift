import Foundation

struct SubscriptionTemplate: Codable, Identifiable {
    let name: String
    let defaultAmount: Decimal
    let cycle: String
    let category: String
    let icon: String
    let color: String

    var id: String { name }

    var billingCycle: BillingCycle {
        BillingCycle(rawValue: cycle) ?? .monthly
    }

    static func loadAll() -> [SubscriptionTemplate] {
        guard let url = Bundle.main.url(forResource: "SubscriptionTemplates", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let templates = try? JSONDecoder().decode([SubscriptionTemplate].self, from: data)
        else { return [] }
        return templates
    }
}
