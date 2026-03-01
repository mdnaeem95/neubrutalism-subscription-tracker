import SwiftUI
import SwiftData

struct SubscriptionListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SubscriptionListViewModel?
    @State private var selectedSubscription: Subscription?

    var body: some View {
        Group {
            if let viewModel {
                SubscriptionListContent(
                    viewModel: viewModel,
                    selectedSubscription: $selectedSubscription
                )
            } else {
                Color.neuBackground
            }
        }
        .task {
            let repo = SubscriptionRepository(modelContext: modelContext)
            let vm = SubscriptionListViewModel(subscriptionRepo: repo)
            vm.loadData()
            viewModel = vm
        }
        .sheet(item: $selectedSubscription) { subscription in
            SubscriptionDetailView(subscription: subscription) {
                viewModel?.loadData()
            }
        }
    }
}

// MARK: - List Content

private struct SubscriptionListContent: View {
    @Bindable var viewModel: SubscriptionListViewModel
    @Binding var selectedSubscription: Subscription?
    @State private var showDeleteAlert = false
    @State private var subscriptionToDelete: Subscription?

    var body: some View {
        VStack(spacing: 0) {
            // Header
            header
                .padding(.horizontal, NeuDesign.spacingMD)
                .padding(.bottom, NeuDesign.spacingSM)

            if viewModel.allSubscriptions.isEmpty {
                Spacer()
                NeuEmptyState(
                    icon: "creditcard",
                    title: "No Subscriptions",
                    message: "Tap the + button to add your first subscription."
                )
                Spacer()
            } else {
                // Search
                searchBar
                    .padding(.horizontal, NeuDesign.spacingMD)
                    .padding(.bottom, NeuDesign.spacingSM)

                // Sort + Filter
                sortFilterBar
                    .padding(.horizontal, NeuDesign.spacingMD)
                    .padding(.bottom, NeuDesign.spacingSM)

                // List
                ScrollView {
                    VStack(spacing: NeuDesign.spacingMD) {
                        if !viewModel.activeSubscriptions.isEmpty {
                            sectionHeader("ACTIVE", count: viewModel.activeSubscriptions.count)
                            ForEach(viewModel.activeSubscriptions, id: \.id) { sub in
                                subscriptionRow(sub)
                            }
                        }

                        if !viewModel.inactiveSubscriptions.isEmpty {
                            sectionHeader("INACTIVE", count: viewModel.inactiveSubscriptions.count)
                                .padding(.top, NeuDesign.spacingSM)
                            ForEach(viewModel.inactiveSubscriptions, id: \.id) { sub in
                                subscriptionRow(sub)
                            }
                        }
                    }
                    .padding(.horizontal, NeuDesign.spacingMD)
                    .padding(.bottom, 100)
                }
            }
        }
        .background(Color.neuBackground)
        .neuAlert(
            isPresented: $showDeleteAlert,
            title: "Delete Subscription?",
            message: "This will permanently remove \(subscriptionToDelete?.name ?? "this subscription").",
            primaryAction: NeuAlertAction("Delete", variant: .danger) {
                if let sub = subscriptionToDelete {
                    viewModel.delete(sub)
                    HapticManager.success()
                }
            },
            secondaryAction: NeuAlertAction("Cancel", variant: .outline)
        )
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Subscriptions")
                .font(.neuH1)
                .foregroundStyle(Color.neuText)
            Spacer()
        }
    }

    // MARK: - Search

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.neuTextSecondary)
            TextField("Search...", text: $viewModel.searchText)
                .font(.neuBody)
        }
        .padding(NeuDesign.spacingSM)
        .background(Color.neuSurface)
        .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                .stroke(Color.neuText, lineWidth: 2)
        )
    }

    // MARK: - Sort & Filter

    private var sortFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: NeuDesign.spacingSM) {
                // Sort
                Menu {
                    ForEach(SubscriptionSortOption.allCases, id: \.self) { option in
                        Button {
                            viewModel.sortOption = option
                        } label: {
                            HStack {
                                Text(option.rawValue)
                                if viewModel.sortOption == option {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 11, weight: .bold))
                        Text(viewModel.sortOption.rawValue)
                            .font(.neuOverline)
                    }
                    .foregroundStyle(Color.neuText)
                    .padding(.horizontal, NeuDesign.spacingSM)
                    .padding(.vertical, NeuDesign.spacingXS + 2)
                    .background(Color.neuSurface)
                    .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
                    .overlay(
                        RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                            .stroke(Color.neuText, lineWidth: 2)
                    )
                }

                // Status filters
                ForEach(SubscriptionStatus.allCases) { status in
                    Button {
                        if viewModel.filterStatus == status {
                            viewModel.filterStatus = nil
                        } else {
                            viewModel.filterStatus = status
                        }
                    } label: {
                        Text(status.displayName)
                            .font(.neuOverline)
                            .foregroundStyle(
                                viewModel.filterStatus == status ? .white : Color.neuText
                            )
                            .padding(.horizontal, NeuDesign.spacingSM)
                            .padding(.vertical, NeuDesign.spacingXS + 2)
                            .background(
                                viewModel.filterStatus == status ? status.color : Color.neuSurface
                            )
                            .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
                            .overlay(
                                RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                                    .stroke(Color.neuText, lineWidth: 2)
                            )
                    }
                }
            }
        }
    }

    // MARK: - Section Header

    private func sectionHeader(_ title: String, count: Int) -> some View {
        HStack {
            Text(title)
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1.5)
            Text("\(count)")
                .font(.neuOverline)
                .foregroundStyle(Color.neuPrimary)
            Spacer()
        }
    }

    // MARK: - Subscription Row

    private func subscriptionRow(_ subscription: Subscription) -> some View {
        Button {
            selectedSubscription = subscription
        } label: {
            HStack(spacing: NeuDesign.spacingSM) {
                Image(systemName: subscription.iconName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color(hex: subscription.colorHex))
                    .frame(width: 40, height: 40)
                    .background(Color(hex: subscription.colorHex).opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    Text(subscription.name)
                        .font(.neuBody)
                        .foregroundStyle(Color.neuText)
                    HStack(spacing: 4) {
                        NeuTag(
                            text: subscription.billingCycle.shortName,
                            color: .neuSecondary
                        )
                        if subscription.status != .active {
                            NeuTag(
                                text: subscription.status.displayName,
                                color: subscription.status.color,
                                textColor: subscription.status == .trial ? .neuText : .white
                            )
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(subscription.formattedAmount)
                        .font(.neuH3)
                        .foregroundStyle(Color.neuText)
                    Text(subscription.nextRenewalDate.urgencyLabel)
                        .font(.spaceMono(size: 10))
                        .foregroundStyle(Color.neuTextSecondary)
                }
            }
            .neuCard()
        }
        .accessibilityLabel("\(subscription.name), \(subscription.formattedAmount), \(subscription.billingCycle.displayName), renews \(subscription.nextRenewalDate.urgencyLabel)")
        .contextMenu {
            Button {
                viewModel.markCancelled(subscription)
            } label: {
                Label("Cancel Subscription", systemImage: "xmark.circle")
            }
            Button(role: .destructive) {
                subscriptionToDelete = subscription
                showDeleteAlert = true
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

#Preview {
    SubscriptionListView()
        .modelContainer(for: [
            Subscription.self,
            Category.self,
            PaymentHistory.self,
            BudgetLimit.self
        ], inMemory: true)
}
