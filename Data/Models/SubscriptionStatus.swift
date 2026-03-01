import SwiftUI

enum SubscriptionStatus: String, Codable, CaseIterable, Identifiable {
    case active
    case trial
    case cancelled
    case paused
    case expired

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .active: "Active"
        case .trial: "Free Trial"
        case .cancelled: "Cancelled"
        case .paused: "Paused"
        case .expired: "Expired"
        }
    }

    var color: Color {
        switch self {
        case .active: .neuAccent
        case .trial: .neuWarning
        case .cancelled: .neuDanger
        case .paused: .neuTextSecondary
        case .expired: .neuTextSecondary
        }
    }

    var icon: String {
        switch self {
        case .active: "checkmark.circle.fill"
        case .trial: "clock.fill"
        case .cancelled: "xmark.circle.fill"
        case .paused: "pause.circle.fill"
        case .expired: "exclamationmark.circle.fill"
        }
    }
}
