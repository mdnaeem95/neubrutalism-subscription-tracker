import SwiftUI
import WidgetKit

struct SmallWidgetView: View {
    let entry: SubtrackrEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Header
            Text("MONTHLY BURN")
                .font(.spaceMono(size: 8, weight: .bold))
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1)

            // Total
            Text(entry.monthlyTotal.formatted())
                .font(.spaceMono(size: 22, weight: .bold))
                .foregroundStyle(Color.neuText)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Spacer()

            // Next renewal
            if let next = entry.upcomingRenewals.first {
                VStack(alignment: .leading, spacing: 2) {
                    Text("NEXT UP")
                        .font(.spaceMono(size: 7, weight: .bold))
                        .foregroundStyle(Color.neuTextSecondary)
                        .tracking(1)

                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color(hex: next.colorHex))
                            .frame(width: 8, height: 8)

                        Text(next.name)
                            .font(.spaceMono(size: 11, weight: .bold))
                            .foregroundStyle(Color.neuText)
                            .lineLimit(1)
                    }

                    Text(renewalLabel(next.daysUntil))
                        .font(.spaceMono(size: 10))
                        .foregroundStyle(urgencyColor(next.daysUntil))
                }
            } else {
                Text("No active subs")
                    .font(.spaceMono(size: 10))
                    .foregroundStyle(Color.neuTextSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(2)
        .containerBackground(for: .widget) {
            Color.neuBackground
        }
        .widgetURL(URL(string: "subtrackr://home"))
    }

    private func renewalLabel(_ days: Int) -> String {
        switch days {
        case ..<0: return "Overdue"
        case 0: return "Today"
        case 1: return "Tomorrow"
        default: return "in \(days) days"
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
