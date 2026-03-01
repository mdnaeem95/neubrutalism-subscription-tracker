import WidgetKit
import Foundation

struct RenewalItem {
    let name: String
    let amount: Decimal
    let iconName: String
    let colorHex: String
    let daysUntil: Int
}

struct SubtrackrEntry: TimelineEntry {
    let date: Date
    let monthlyTotal: Decimal
    let upcomingRenewals: [RenewalItem]

    static let placeholder = SubtrackrEntry(
        date: .now,
        monthlyTotal: 127.43,
        upcomingRenewals: [
            RenewalItem(name: "Netflix", amount: 15.99, iconName: "play.rectangle.fill", colorHex: "#E50914", daysUntil: 2),
            RenewalItem(name: "Spotify", amount: 9.99, iconName: "music.note", colorHex: "#1DB954", daysUntil: 5),
            RenewalItem(name: "iCloud+", amount: 2.99, iconName: "icloud.fill", colorHex: "#4D96FF", daysUntil: 8),
        ]
    )
}
