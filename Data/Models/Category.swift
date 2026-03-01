import SwiftData
import Foundation

@Model
final class Category {
    var id: UUID
    var name: String
    var iconName: String
    var colorHex: String
    var sortOrder: Int
    var isDefault: Bool

    @Relationship(inverse: \Subscription.category)
    var subscriptions: [Subscription]

    init(
        name: String,
        iconName: String,
        colorHex: String,
        sortOrder: Int,
        isDefault: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.iconName = iconName
        self.colorHex = colorHex
        self.sortOrder = sortOrder
        self.isDefault = isDefault
        self.subscriptions = []
    }

    static let defaults: [(name: String, icon: String, color: String)] = [
        ("Entertainment", "tv", "#FF6B9D"),
        ("Music", "music.note", "#9B59B6"),
        ("Productivity", "laptopcomputer", "#4D96FF"),
        ("Cloud Storage", "cloud", "#4ECDC4"),
        ("Health & Fitness", "heart", "#FF6B6B"),
        ("News & Reading", "newspaper", "#FFD93D"),
        ("Food & Delivery", "fork.knife", "#FF8A50"),
        ("Gaming", "gamecontroller", "#6BCB77"),
        ("Finance", "dollarsign.circle", "#1ABC9C"),
        ("Other", "square.grid.2x2", "#95A5A6"),
    ]
}
