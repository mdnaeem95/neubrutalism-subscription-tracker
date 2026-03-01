import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: CalendarViewModel?

    var body: some View {
        Group {
            if let viewModel {
                CalendarContentView(viewModel: viewModel)
            } else {
                Color.neuBackground
            }
        }
        .task {
            let repo = SubscriptionRepository(modelContext: modelContext)
            let vm = CalendarViewModel(subscriptionRepo: repo)
            vm.loadData()
            viewModel = vm
        }
    }
}

// MARK: - Calendar Content

private struct CalendarContentView: View {
    @Bindable var viewModel: CalendarViewModel

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private let weekdays = Calendar.current.shortWeekdaySymbols

    var body: some View {
        ScrollView {
            VStack(spacing: NeuDesign.spacingMD) {
                headerSection
                monthNavigation
                monthTotalCard
                calendarGrid
                selectedDaySection
            }
            .padding(.horizontal, NeuDesign.spacingMD)
            .padding(.bottom, 100)
        }
        .background(Color.neuBackground)
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            Text("Calendar")
                .font(.neuH1)
                .foregroundStyle(Color.neuText)
            Spacer()
            Button {
                viewModel.goToToday()
            } label: {
                Text("Today")
                    .font(.spaceMono(size: 13, weight: .bold))
                    .foregroundStyle(Color.neuPrimary)
                    .padding(.horizontal, NeuDesign.spacingSM)
                    .padding(.vertical, NeuDesign.spacingXS)
                    .background(Color.neuPrimary.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.neuPrimary, lineWidth: 2)
                    )
            }
        }
        .padding(.top, NeuDesign.spacingSM)
    }

    // MARK: - Month Navigation

    private var monthNavigation: some View {
        HStack {
            Button { viewModel.goToPreviousMonth() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.neuText)
                    .frame(width: 36, height: 36)
            }

            Spacer()

            Text(viewModel.currentMonthTitle.uppercased())
                .font(.neuH3)
                .foregroundStyle(Color.neuText)

            Spacer()

            Button { viewModel.goToNextMonth() } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.neuText)
                    .frame(width: 36, height: 36)
            }
        }
    }

    // MARK: - Month Total

    private var monthTotalCard: some View {
        NeuCard(backgroundColor: .neuSecondary) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("MONTH TOTAL")
                        .font(.neuOverline)
                        .foregroundStyle(.white.opacity(0.8))
                        .tracking(1.5)
                    Text(viewModel.monthTotal.formatted())
                        .font(.neuH1)
                        .foregroundStyle(.white)
                }
                Spacer()
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
    }

    // MARK: - Calendar Grid

    private var calendarGrid: some View {
        NeuCard {
            VStack(spacing: NeuDesign.spacingSM) {
                // Weekday headers
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(weekdays, id: \.self) { day in
                        Text(day.prefix(2).uppercased())
                            .font(.spaceMono(size: 10, weight: .bold))
                            .foregroundStyle(Color.neuTextSecondary)
                            .frame(maxWidth: .infinity)
                    }
                }

                // Day cells
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(viewModel.daysInMonth) { day in
                        if day.isBlank {
                            Color.clear.frame(height: 48)
                        } else {
                            DayCell(
                                day: day,
                                isSelected: isSameDay(day.date, viewModel.selectedDate)
                            ) {
                                withAnimation(.spring(response: NeuDesign.buttonSpringResponse, dampingFraction: NeuDesign.buttonSpringDamping)) {
                                    viewModel.selectedDate = day.date
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Selected Day

    private var selectedDaySection: some View {
        Group {
            if viewModel.selectedDate != nil {
                VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
                    Text(viewModel.selectedDate?.shortFormatted.uppercased() ?? "")
                        .font(.neuOverline)
                        .foregroundStyle(Color.neuTextSecondary)
                        .tracking(1.5)

                    if viewModel.selectedDaySubscriptions.isEmpty {
                        NeuCard {
                            HStack {
                                Image(systemName: "checkmark.circle")
                                    .foregroundStyle(Color.neuAccent)
                                Text("No renewals on this day")
                                    .font(.neuBody)
                                    .foregroundStyle(Color.neuTextSecondary)
                                Spacer()
                            }
                        }
                    } else {
                        ForEach(viewModel.selectedDaySubscriptions, id: \.id) { sub in
                            NeuCard {
                                HStack(spacing: NeuDesign.spacingSM) {
                                    Image(systemName: sub.iconName)
                                        .font(.system(size: 18, weight: .bold))
                                        .foregroundStyle(Color(hex: sub.colorHex))
                                        .frame(width: 36, height: 36)
                                        .background(Color(hex: sub.colorHex).opacity(0.15))
                                        .clipShape(RoundedRectangle(cornerRadius: 8))

                                    Text(sub.name)
                                        .font(.neuBody)
                                        .foregroundStyle(Color.neuText)

                                    Spacer()

                                    Text(sub.formattedAmount)
                                        .font(.neuH3)
                                        .foregroundStyle(Color.neuText)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func isSameDay(_ a: Date?, _ b: Date?) -> Bool {
        guard let a, let b else { return false }
        return Calendar.current.isDate(a, inSameDayAs: b)
    }
}

// MARK: - Day Cell

private struct DayCell: View {
    let day: CalendarDay
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 2) {
                Text("\(day.dayNumber)")
                    .font(.spaceMono(size: 13, weight: day.isToday || isSelected ? .bold : .regular))
                    .foregroundStyle(dayTextColor)

                if day.hasRenewals {
                    HStack(spacing: 2) {
                        ForEach(Array(day.subscriptions.prefix(3)), id: \.id) { sub in
                            Circle()
                                .fill(Color(hex: sub.colorHex))
                                .frame(width: 5, height: 5)
                        }
                    }
                } else {
                    Spacer().frame(height: 5)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(dayBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.neuPrimary : Color.clear, lineWidth: 2)
            )
        }
    }

    private var dayTextColor: Color {
        if isSelected { return .neuPrimary }
        if day.isToday { return .neuPrimary }
        return .neuText
    }

    private var dayBackground: Color {
        if isSelected { return Color.neuPrimary.opacity(0.1) }
        if day.isToday { return Color.neuPrimary.opacity(0.05) }
        return .clear
    }
}

#Preview {
    CalendarView()
        .modelContainer(for: [
            Subscription.self,
            Category.self,
            PaymentHistory.self,
            BudgetLimit.self
        ], inMemory: true)
}
