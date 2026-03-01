import SwiftUI

struct OnboardingPageData: Identifiable {
    let id = UUID()
    let color: Color
    let icon: String
    let headline: String
    let body: String
}

extension OnboardingPageData {
    static let pages: [OnboardingPageData] = [
        OnboardingPageData(
            color: .neuPrimary,
            icon: "dollarsign.circle.fill",
            headline: "Know Where Your\nMoney Goes",
            body: "Track every subscription in one place. No bank login needed."
        ),
        OnboardingPageData(
            color: .neuSecondary,
            icon: "bell.fill",
            headline: "Never Get\nSurprised Again",
            body: "Get reminders before renewals. Cancel what you don't need."
        ),
        OnboardingPageData(
            color: .neuAccent,
            icon: "chart.bar.fill",
            headline: "See the\nFull Picture",
            body: "Monthly totals, upcoming renewals, and spending by category."
        ),
    ]
}
