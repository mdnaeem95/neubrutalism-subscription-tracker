import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: HomeViewModel?

    var body: some View {
        Group {
            if let viewModel {
                HomeContentView(viewModel: viewModel)
            } else {
                Color.neuBackground
            }
        }
        .task {
            let repo = SubscriptionRepository(modelContext: modelContext)
            let vm = HomeViewModel(subscriptionRepo: repo)
            vm.loadData()
            viewModel = vm
        }
    }
}

// MARK: - Home Content

private struct HomeContentView: View {
    @Bindable var viewModel: HomeViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: NeuDesign.spacingMD) {
                headerSection
                monthlyBurnCard
                annualProjectionCard
                upcomingRenewalsSection
                if !viewModel.recentlyAdded.isEmpty {
                    recentlyAddedSection
                }
                quickStatsRow
            }
            .padding(.horizontal, NeuDesign.spacingMD)
            .padding(.bottom, 100) // space for tab bar
        }
        .background(Color.neuBackground)
        .refreshable {
            viewModel.loadData()
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("SubTrack")
                    .font(.neuH1)
                    .foregroundStyle(Color.neuText)
                Text(viewModel.currentMonthYear.uppercased())
                    .font(.neuOverline)
                    .foregroundStyle(Color.neuTextSecondary)
                    .tracking(1.5)
            }
            Spacer()
        }
        .padding(.top, NeuDesign.spacingSM)
    }

    // MARK: - Monthly Burn Card

    private var monthlyBurnCard: some View {
        NeuCard(backgroundColor: .neuPrimary) {
            VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
                Text("MONTHLY BURN")
                    .font(.neuOverline)
                    .foregroundStyle(.white.opacity(0.8))
                    .tracking(1.5)

                AnimatedCounter(
                    value: viewModel.monthlyTotal,
                    font: .neuDisplay,
                    color: .white
                )

                HStack {
                    Text("per month")
                        .font(.neuCaption)
                        .foregroundStyle(.white.opacity(0.8))
                    Spacer()
                    Text("\(viewModel.activeCount) active")
                        .font(.neuCaption)
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Monthly burn: \(viewModel.monthlyTotal.formatted()), \(viewModel.activeCount) active subscriptions")
    }

    // MARK: - Annual Projection Card

    private var annualProjectionCard: some View {
        NeuCard {
            HStack {
                VStack(alignment: .leading, spacing: NeuDesign.spacingXS) {
                    Text("ANNUAL PROJECTION")
                        .font(.neuOverline)
                        .foregroundStyle(Color.neuTextSecondary)
                        .tracking(1.5)

                    AnimatedCounter(
                        value: viewModel.annualProjection,
                        font: .neuH1,
                        color: .neuText
                    )
                }

                Spacer()

                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Color.neuSecondary)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Annual projection: \(viewModel.annualProjection.formatted())")
    }

    // MARK: - Upcoming Renewals

    private var upcomingRenewalsSection: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            Text("UPCOMING RENEWALS")
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1.5)

            if viewModel.upcomingRenewals.isEmpty {
                NeuCard {
                    HStack(spacing: NeuDesign.spacingSM) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(Color.neuAccent)
                        Text("No renewals in the next 7 days")
                            .font(.neuBody)
                            .foregroundStyle(Color.neuTextSecondary)
                        Spacer()
                    }
                }
            } else {
                ForEach(viewModel.upcomingRenewals, id: \.id) { sub in
                    UpcomingRenewalRow(subscription: sub)
                }
            }
        }
    }

    // MARK: - Recently Added

    private var recentlyAddedSection: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            Text("RECENTLY ADDED")
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1.5)

            ForEach(viewModel.recentlyAdded, id: \.id) { sub in
                NeuCard {
                    HStack(spacing: NeuDesign.spacingSM) {
                        Image(systemName: sub.iconName)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(Color(hex: sub.colorHex))
                            .frame(width: 36, height: 36)
                            .background(Color(hex: sub.colorHex).opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(sub.name)
                                .font(.neuBody)
                                .foregroundStyle(Color.neuText)
                            Text(sub.billingCycle.displayName)
                                .font(.neuCaption)
                                .foregroundStyle(Color.neuTextSecondary)
                        }

                        Spacer()

                        Text(sub.formattedAmount)
                            .font(.neuH3)
                            .foregroundStyle(Color.neuText)
                    }
                }
            }
        }
    }

    // MARK: - Quick Stats

    private var quickStatsRow: some View {
        HStack(spacing: NeuDesign.spacingSM) {
            QuickStatCard(
                title: "ACTIVE",
                value: "\(viewModel.activeCount)",
                color: .neuAccent
            )

            QuickStatCard(
                title: "AVG/MO",
                value: viewModel.averageMonthly.formatted(),
                color: .neuSecondary
            )

            QuickStatCard(
                title: "TOP",
                value: viewModel.mostExpensive?.formattedMonthlyAmount ?? "—",
                color: .neuPrimary
            )
        }
    }
}

// MARK: - Upcoming Renewal Row

private struct UpcomingRenewalRow: View {
    let subscription: Subscription

    private var urgencyColor: Color {
        let days = subscription.nextRenewalDate.daysUntil
        switch days {
        case ..<0: return .neuDanger
        case 0...1: return .neuDanger
        case 2...5: return .neuWarning
        default: return .neuAccent
        }
    }

    var body: some View {
        NeuCard {
            HStack(spacing: NeuDesign.spacingSM) {
                Image(systemName: subscription.iconName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color(hex: subscription.colorHex))
                    .frame(width: 36, height: 36)
                    .background(Color(hex: subscription.colorHex).opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    Text(subscription.name)
                        .font(.neuBody)
                        .foregroundStyle(Color.neuText)
                    Text(subscription.nextRenewalDate.urgencyLabel)
                        .font(.neuCaption)
                        .foregroundStyle(urgencyColor)
                }

                Spacer()

                Text(subscription.formattedAmount)
                    .font(.neuH3)
                    .foregroundStyle(Color.neuText)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(subscription.name), \(subscription.formattedAmount), renews \(subscription.nextRenewalDate.urgencyLabel)")
    }
}

// MARK: - Quick Stat Card

private struct QuickStatCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: NeuDesign.spacingXS) {
            Text(title)
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1)

            Text(value)
                .font(.neuH3)
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .neuCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [
            Subscription.self,
            Category.self,
            PaymentHistory.self,
            BudgetLimit.self
        ], inMemory: true)
}
