import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
    let entry: SubtrackrEntry

    var body: some View {
        HStack(spacing: 12) {
            // Left: Monthly total
            VStack(alignment: .leading, spacing: 4) {
                Text("MONTHLY")
                    .font(.spaceMono(size: 8, weight: .bold))
                    .foregroundStyle(.white.opacity(0.8))
                    .tracking(1)

                Text(entry.monthlyTotal.formatted())
                    .font(.spaceMono(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Spacer()

                Text("per month")
                    .font(.spaceMono(size: 8))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(10)
            .frame(maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.neuPrimary)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.neuText, lineWidth: 2)
                    )
            )
            .frame(width: 120)

            // Right: Upcoming renewals
            VStack(alignment: .leading, spacing: 0) {
                Text("UPCOMING")
                    .font(.spaceMono(size: 8, weight: .bold))
                    .foregroundStyle(Color.neuTextSecondary)
                    .tracking(1)
                    .padding(.bottom, 4)

                if entry.upcomingRenewals.isEmpty {
                    Spacer()
                    Text("No upcoming renewals")
                        .font(.spaceMono(size: 10))
                        .foregroundStyle(Color.neuTextSecondary)
                    Spacer()
                } else {
                    ForEach(Array(entry.upcomingRenewals.prefix(3).enumerated()), id: \.offset) { _, renewal in
                        renewalRow(renewal)
                        if renewal.name != entry.upcomingRenewals.prefix(3).last?.name {
                            Divider()
                                .padding(.vertical, 2)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(2)
        .containerBackground(for: .widget) {
            Color.neuBackground
        }
        .widgetURL(URL(string: "subtrackr://subscriptions"))
    }

    private func renewalRow(_ item: RenewalItem) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(Color(hex: item.colorHex))
                .frame(width: 8, height: 8)

            Text(item.name)
                .font(.spaceMono(size: 11))
                .foregroundStyle(Color.neuText)
                .lineLimit(1)

            Spacer()

            Text(item.amount.formatted())
                .font(.spaceMono(size: 10, weight: .bold))
                .foregroundStyle(Color.neuText)
                .lineLimit(1)

            Text(shortLabel(item.daysUntil))
                .font(.spaceMono(size: 9))
                .foregroundStyle(urgencyColor(item.daysUntil))
                .frame(width: 36, alignment: .trailing)
        }
    }

    private func shortLabel(_ days: Int) -> String {
        switch days {
        case ..<0: return "late"
        case 0: return "today"
        case 1: return "1d"
        default: return "\(days)d"
        }
    }

    private func urgencyColor(_ days: Int) -> Color {
        switch days {
        case ..<0: return .neuDanger
        case 0...1: return .neuDanger
        case 2...5: return .neuWarning
        default: return .neuAccent
        }
    }
}
