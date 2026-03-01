import SwiftUI
import SwiftData
import WidgetKit

struct SubscriptionDetailView: View {
    let subscription: Subscription
    var onUpdate: () -> Void = {}
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var showDeleteAlert = false
    @State private var showCancelAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: NeuDesign.spacingMD) {
                    heroCard
                    detailsSection
                    billingSection
                    if subscription.status == .active || subscription.status == .trial {
                        actionsSection
                    }
                }
                .padding(.horizontal, NeuDesign.spacingMD)
                .padding(.bottom, NeuDesign.spacingXL)
            }
            .background(Color.neuBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.neuBody)
                }
            }
        }
        .neuAlert(
            isPresented: $showDeleteAlert,
            title: "Delete Subscription?",
            message: "This will permanently remove \(subscription.name).",
            primaryAction: NeuAlertAction("Delete", variant: .danger) {
                modelContext.delete(subscription)
                try? modelContext.save()
                onUpdate()
                WidgetCenter.shared.reloadAllTimelines()
                Task {
                    let repo = SubscriptionRepository(modelContext: modelContext)
                    await NotificationService.shared.refreshRetentionNotifications(using: repo)
                }
                HapticManager.success()
                dismiss()
            },
            secondaryAction: NeuAlertAction("Keep", variant: .outline)
        )
        .neuAlert(
            isPresented: $showCancelAlert,
            title: "Cancel Subscription?",
            message: "\(subscription.name) will be marked as cancelled.",
            primaryAction: NeuAlertAction("Cancel It", variant: .danger) {
                subscription.status = .cancelled
                subscription.cancellationDate = .now
                subscription.updatedAt = .now
                onUpdate()
                WidgetCenter.shared.reloadAllTimelines()
                Task {
                    let repo = SubscriptionRepository(modelContext: modelContext)
                    await NotificationService.shared.refreshRetentionNotifications(using: repo)
                }
                HapticManager.success()
            },
            secondaryAction: NeuAlertAction("Keep Active", variant: .outline)
        )
    }

    // MARK: - Hero Card

    private var heroCard: some View {
        NeuCard(backgroundColor: Color(hex: subscription.colorHex)) {
            VStack(spacing: NeuDesign.spacingSM) {
                Image(systemName: subscription.iconName)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 72, height: 72)
                    .background(.white.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))

                Text(subscription.name)
                    .font(.neuH1)
                    .foregroundStyle(.white)

                Text(subscription.formattedAmount)
                    .font(.neuDisplay)
                    .foregroundStyle(.white)

                HStack(spacing: NeuDesign.spacingSM) {
                    NeuTag(
                        text: subscription.billingCycle.displayName,
                        color: .white.opacity(0.3),
                        textColor: .white
                    )
                    NeuTag(
                        text: subscription.status.displayName,
                        color: .white.opacity(0.3),
                        textColor: .white,
                        icon: subscription.status.icon
                    )
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Details

    private var detailsSection: some View {
        VStack(spacing: NeuDesign.spacingSM) {
            detailRow("Monthly Equivalent", value: subscription.formattedMonthlyAmount)
            detailRow("Annual Cost", value: subscription.annualAmount.formatted())
            detailRow("Category", value: subscription.category?.name ?? "Uncategorized")
            detailRow("Start Date", value: subscription.startDate.shortFormatted)
            detailRow("Next Renewal", value: subscription.nextRenewalDate.shortFormatted)

            if subscription.status == .trial, let trialEnd = subscription.trialEndDate {
                detailRow("Trial Ends", value: trialEnd.shortFormatted)
            }

            if subscription.status == .cancelled, let cancelDate = subscription.cancellationDate {
                detailRow("Cancelled", value: cancelDate.shortFormatted)
            }

            if subscription.isReminderEnabled {
                detailRow("Reminder", value: "\(subscription.reminderDaysBefore) days before")
            }

            if !subscription.notes.isEmpty {
                VStack(alignment: .leading, spacing: NeuDesign.spacingXS) {
                    Text("NOTES")
                        .font(.neuOverline)
                        .foregroundStyle(Color.neuTextSecondary)
                        .tracking(1.5)
                    Text(subscription.notes)
                        .font(.neuBody)
                        .foregroundStyle(Color.neuText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .neuCard()
            }
        }
    }

    private func detailRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.neuBody)
                .foregroundStyle(Color.neuTextSecondary)
            Spacer()
            Text(value)
                .font(.neuBody)
                .foregroundStyle(Color.neuText)
        }
        .neuCard()
    }

    // MARK: - Billing

    private var billingSection: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            Text("COST BREAKDOWN")
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1.5)

            NeuCard {
                HStack(spacing: NeuDesign.spacingMD) {
                    costColumn(label: "WEEKLY", amount: subscription.monthlyAmount / Decimal(52) * 12)
                    Divider().frame(height: 40)
                    costColumn(label: "MONTHLY", amount: subscription.monthlyAmount)
                    Divider().frame(height: 40)
                    costColumn(label: "YEARLY", amount: subscription.annualAmount)
                }
            }
        }
    }

    private func costColumn(label: String, amount: Decimal) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.spaceMono(size: 9, weight: .bold))
                .foregroundStyle(Color.neuTextSecondary)
            Text(amount.formatted())
                .font(.spaceMono(size: 13, weight: .bold))
                .foregroundStyle(Color.neuText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Actions

    private var actionsSection: some View {
        VStack(spacing: NeuDesign.spacingSM) {
            Button("Cancel Subscription") {
                showCancelAlert = true
            }
            .neuButtonStyle(.danger)

            Button("Delete") {
                showDeleteAlert = true
            }
            .neuButtonStyle(.outline)
        }
    }
}

#Preview {
    SubscriptionDetailView(
        subscription: Subscription(
            name: "Netflix",
            amount: 15.49,
            billingCycle: .monthly,
            iconName: "play.rectangle.fill",
            colorHex: "#E50914"
        )
    )
}
