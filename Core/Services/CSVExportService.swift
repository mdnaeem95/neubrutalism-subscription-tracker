import Foundation

@MainActor
final class CSVExportService {
    static let shared = CSVExportService()

    private init() {}

    func exportSubscriptions(_ subscriptions: [Subscription]) throws -> URL {
        var csv = "Name,Amount,Currency,Billing Cycle,Monthly Equivalent,Category,Status,Start Date,Next Renewal,Notes\n"

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short

        for sub in subscriptions {
            let fields = [
                escapeCSV(sub.name),
                "\(sub.amount)",
                sub.currencyCode,
                sub.billingCycle.displayName,
                "\(sub.monthlyAmount)",
                sub.category?.name ?? "Uncategorized",
                sub.status.displayName,
                dateFormatter.string(from: sub.startDate),
                dateFormatter.string(from: sub.nextRenewalDate),
                escapeCSV(sub.notes),
            ]
            csv += fields.joined(separator: ",") + "\n"
        }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("subtrackr_export_\(Date.now.timeIntervalSince1970).csv")
        try csv.write(to: tempURL, atomically: true, encoding: .utf8)
        return tempURL
    }

    private func escapeCSV(_ string: String) -> String {
        if string.contains(",") || string.contains("\"") || string.contains("\n") {
            return "\"\(string.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return string
    }
}
