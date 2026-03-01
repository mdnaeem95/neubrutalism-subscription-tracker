import SwiftUI
import SwiftData
import Charts

struct AnalyticsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AnalyticsViewModel?

    var body: some View {
        Group {
            if let viewModel {
                AnalyticsContentView(viewModel: viewModel)
            } else {
                Color.neuBackground
            }
        }
        .task {
            let repo = SubscriptionRepository(modelContext: modelContext)
            let vm = AnalyticsViewModel(subscriptionRepo: repo)
            vm.loadData()
            viewModel = vm
        }
    }
}

// MARK: - Content

private struct AnalyticsContentView: View {
    @Bindable var viewModel: AnalyticsViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: NeuDesign.spacingMD) {
                    summaryCards
                    monthlyTrendChart
                    categoryBreakdownSection
                    topAndBottom
                }
                .padding(.horizontal, NeuDesign.spacingMD)
                .padding(.bottom, NeuDesign.spacingXL)
            }
            .background(Color.neuBackground)
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Summary

    private var summaryCards: some View {
        HStack(spacing: NeuDesign.spacingSM) {
            NeuCard(backgroundColor: .neuPrimary) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("MONTHLY")
                        .font(.neuOverline)
                        .foregroundStyle(.white.opacity(0.8))
                    Text(viewModel.monthlyTotal.formatted())
                        .font(.neuH2)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            NeuCard(backgroundColor: .neuSecondary) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("ANNUAL")
                        .font(.neuOverline)
                        .foregroundStyle(.white.opacity(0.8))
                    Text(viewModel.annualProjection.formatted())
                        .font(.neuH2)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // MARK: - Monthly Trend

    private var monthlyTrendChart: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            Text("MONTHLY TREND")
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1.5)

            NeuCard {
                Chart(viewModel.monthlyTrend) { item in
                    BarMark(
                        x: .value("Month", item.month),
                        y: .value("Amount", Double(truncating: item.amount as NSDecimalNumber))
                    )
                    .foregroundStyle(Color.neuPrimary)
                    .cornerRadius(6)
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let doubleVal = value.as(Double.self) {
                                Text(Decimal(doubleVal).formatted())
                                    .font(.spaceMono(size: 9))
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisValueLabel {
                            if let str = value.as(String.self) {
                                Text(str)
                                    .font(.spaceMono(size: 10, weight: .bold))
                            }
                        }
                    }
                }
                .frame(height: 200)
            }
        }
    }

    // MARK: - Category Breakdown

    private var categoryBreakdownSection: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            Text("BY CATEGORY")
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1.5)

            if viewModel.categoryBreakdown.isEmpty {
                NeuCard {
                    Text("Add subscriptions to see category breakdown")
                        .font(.neuBody)
                        .foregroundStyle(Color.neuTextSecondary)
                        .frame(maxWidth: .infinity)
                }
            } else {
                NeuCard {
                    VStack(spacing: NeuDesign.spacingSM) {
                        // Donut chart
                        Chart(viewModel.categoryBreakdown) { item in
                            SectorMark(
                                angle: .value("Amount", Double(truncating: item.amount as NSDecimalNumber)),
                                innerRadius: .ratio(0.6),
                                angularInset: 2
                            )
                            .foregroundStyle(Color(hex: item.colorHex))
                        }
                        .frame(height: 180)

                        // Legend
                        ForEach(viewModel.categoryBreakdown) { cat in
                            HStack(spacing: NeuDesign.spacingSM) {
                                Circle()
                                    .fill(Color(hex: cat.colorHex))
                                    .frame(width: 10, height: 10)
                                Text(cat.name)
                                    .font(.neuCaption)
                                    .foregroundStyle(Color.neuText)
                                Spacer()
                                Text("\(Int(cat.percentage))%")
                                    .font(.spaceMono(size: 12, weight: .bold))
                                    .foregroundStyle(Color.neuTextSecondary)
                                Text(cat.amount.formatted())
                                    .font(.spaceMono(size: 12, weight: .bold))
                                    .foregroundStyle(Color.neuText)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Top & Bottom

    private var topAndBottom: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            if !viewModel.topSubscriptions.isEmpty {
                Text("MOST EXPENSIVE")
                    .font(.neuOverline)
                    .foregroundStyle(Color.neuTextSecondary)
                    .tracking(1.5)

                ForEach(viewModel.topSubscriptions, id: \.id) { sub in
                    subscriptionRow(sub)
                }
            }

            if !viewModel.bottomSubscriptions.isEmpty {
                Text("LEAST EXPENSIVE")
                    .font(.neuOverline)
                    .foregroundStyle(Color.neuTextSecondary)
                    .tracking(1.5)
                    .padding(.top, NeuDesign.spacingSM)

                ForEach(viewModel.bottomSubscriptions, id: \.id) { sub in
                    subscriptionRow(sub)
                }
            }
        }
    }

    private func subscriptionRow(_ sub: Subscription) -> some View {
        NeuCard {
            HStack(spacing: NeuDesign.spacingSM) {
                Image(systemName: sub.iconName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color(hex: sub.colorHex))
                    .frame(width: 32, height: 32)
                    .background(Color(hex: sub.colorHex).opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 6))

                Text(sub.name)
                    .font(.neuBody)
                    .foregroundStyle(Color.neuText)

                Spacer()

                Text(sub.formattedMonthlyAmount)
                    .font(.neuH3)
                    .foregroundStyle(Color.neuText)

                Text("/mo")
                    .font(.neuCaption)
                    .foregroundStyle(Color.neuTextSecondary)
            }
        }
    }
}

#Preview {
    AnalyticsView()
        .modelContainer(for: [
            Subscription.self,
            Category.self,
            PaymentHistory.self,
            BudgetLimit.self
        ], inMemory: true)
}
