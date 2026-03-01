import SwiftUI
import SwiftData

struct AddSubscriptionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AddSubscriptionViewModel?

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    if viewModel.showManualForm {
                        ManualEntryForm(viewModel: viewModel, onSave: handleSave)
                    } else {
                        TemplatePickerView(viewModel: viewModel)
                    }
                } else {
                    ProgressView()
                }
            }
            .background(Color.neuBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        if viewModel?.showManualForm == true {
                            viewModel?.showManualForm = false
                        } else {
                            dismiss()
                        }
                    } label: {
                        Text(viewModel?.showManualForm == true ? "Back" : "Cancel")
                            .font(.neuBody)
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text(viewModel?.showManualForm == true ? "New Subscription" : "Choose Template")
                        .font(.neuH3)
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { viewModel?.showPaywall ?? false },
            set: { viewModel?.showPaywall = $0 }
        )) {
            PaywallView()
        }
        .task {
            let subRepo = SubscriptionRepository(modelContext: modelContext)
            let catRepo = CategoryRepository(modelContext: modelContext)
            let vm = AddSubscriptionViewModel(subscriptionRepo: subRepo, categoryRepo: catRepo)
            vm.loadData()
            if vm.hitLimit {
                vm.showPaywall = true
            }
            viewModel = vm
        }
    }

    private func handleSave() {
        HapticManager.medium()
        dismiss()
    }
}

// MARK: - Template Picker

private struct TemplatePickerView: View {
    @Bindable var viewModel: AddSubscriptionViewModel

    let columns = [
        GridItem(.flexible(), spacing: NeuDesign.spacingSM),
        GridItem(.flexible(), spacing: NeuDesign.spacingSM),
        GridItem(.flexible(), spacing: NeuDesign.spacingSM),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: NeuDesign.spacingMD) {
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Color.neuTextSecondary)
                    TextField("Search templates...", text: $viewModel.searchText)
                        .font(.neuBody)
                }
                .padding(NeuDesign.spacingSM)
                .background(Color.neuSurface)
                .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
                .overlay(
                    RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                        .stroke(Color.neuText, lineWidth: 2)
                )

                // Custom entry button
                Button {
                    viewModel.startCustomEntry()
                } label: {
                    HStack(spacing: NeuDesign.spacingSM) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(Color.neuPrimary)
                        Text("Custom Subscription")
                            .font(.neuH3)
                            .foregroundStyle(Color.neuText)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Color.neuTextSecondary)
                    }
                    .neuCard()
                }

                // Template grid
                LazyVGrid(columns: columns, spacing: NeuDesign.spacingSM) {
                    ForEach(viewModel.filteredTemplates) { template in
                        TemplateCell(template: template) {
                            viewModel.selectTemplate(template)
                        }
                    }
                }
            }
            .padding(.horizontal, NeuDesign.spacingMD)
            .padding(.bottom, NeuDesign.spacingXL)
        }
    }
}

private struct TemplateCell: View {
    let template: SubscriptionTemplate
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: NeuDesign.spacingXS) {
                Image(systemName: template.icon)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color(hex: template.color))
                    .frame(width: 40, height: 40)
                    .background(Color(hex: template.color).opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                Text(template.name)
                    .font(.spaceMono(size: 11, weight: .bold))
                    .foregroundStyle(Color.neuText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(template.defaultAmount.formatted())
                    .font(.spaceMono(size: 10))
                    .foregroundStyle(Color.neuTextSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, NeuDesign.spacingSM)
            .padding(.horizontal, NeuDesign.spacingXS)
            .neuCard()
        }
    }
}

// MARK: - Manual Entry Form

private struct ManualEntryForm: View {
    @Bindable var viewModel: AddSubscriptionViewModel
    let onSave: () -> Void

    @State private var showIconPicker = false

    var body: some View {
        ScrollView {
            VStack(spacing: NeuDesign.spacingMD) {
                // Icon + Color preview
                iconPreview

                // Name
                NeuTextField(
                    label: "Name",
                    text: $viewModel.name,
                    placeholder: "e.g. Netflix",
                    isError: viewModel.nameError != nil,
                    errorMessage: viewModel.nameError ?? ""
                )
                .onChange(of: viewModel.name) { _, _ in viewModel.validateName() }

                // Amount
                NeuTextField(
                    label: "Amount",
                    text: $viewModel.amountText,
                    placeholder: "0.00",
                    keyboardType: .decimalPad,
                    isError: viewModel.amountError != nil,
                    errorMessage: viewModel.amountError ?? ""
                )
                .onChange(of: viewModel.amountText) { _, _ in viewModel.validateAmount() }

                // Billing Cycle
                pickerSection(label: "BILLING CYCLE") {
                    Picker("Cycle", selection: $viewModel.billingCycle) {
                        ForEach(BillingCycle.allCases) { cycle in
                            Text(cycle.displayName).tag(cycle)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Start Date
                dateSection(label: "START DATE", date: $viewModel.startDate)

                // Category
                categoryPicker

                // Free Trial
                NeuToggle(label: "Free Trial", isOn: $viewModel.hasTrial)
                    .neuCard()

                if viewModel.hasTrial {
                    dateSection(label: "TRIAL END DATE", date: $viewModel.trialEndDate)
                }

                // Auto-renew
                NeuToggle(label: "Auto-renew", isOn: $viewModel.isAutoRenew)
                    .neuCard()

                // Reminder
                NeuToggle(
                    label: "Renewal Reminder",
                    isOn: $viewModel.reminderEnabled,
                    description: "\(viewModel.reminderDaysBefore) days before"
                )
                .neuCard()

                if viewModel.reminderEnabled {
                    pickerSection(label: "REMIND ME") {
                        Picker("Days", selection: $viewModel.reminderDaysBefore) {
                            Text("1 day").tag(1)
                            Text("2 days").tag(2)
                            Text("3 days").tag(3)
                            Text("5 days").tag(5)
                            Text("7 days").tag(7)
                        }
                        .pickerStyle(.segmented)
                    }
                }

                // Notes
                NeuTextField(
                    label: "Notes",
                    text: $viewModel.notes,
                    placeholder: "Optional notes..."
                )

                // Save Button
                Button("Add Subscription") {
                    do {
                        _ = try viewModel.save()
                        onSave()
                    } catch {
                        // Validation errors shown inline
                    }
                }
                .neuButtonStyle(.primary)
                .disabled(!viewModel.isValid)
                .opacity(viewModel.isValid ? 1 : 0.6)
                .padding(.top, NeuDesign.spacingSM)
            }
            .padding(.horizontal, NeuDesign.spacingMD)
            .padding(.bottom, NeuDesign.spacingXL)
        }
    }

    // MARK: - Icon Preview

    private var iconPreview: some View {
        HStack(spacing: NeuDesign.spacingMD) {
            Button { showIconPicker = true } label: {
                Image(systemName: viewModel.iconName)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Color(hex: viewModel.colorHex))
                    .frame(width: 56, height: 56)
                    .background(Color(hex: viewModel.colorHex).opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: NeuDesign.cornerRadius))
                    .overlay(
                        RoundedRectangle(cornerRadius: NeuDesign.cornerRadius)
                            .stroke(Color.neuText, lineWidth: 2)
                    )
            }
            .sheet(isPresented: $showIconPicker) {
                IconPickerView(
                    selectedIcon: $viewModel.iconName,
                    selectedColor: $viewModel.colorHex
                )
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(viewModel.name.isEmpty ? "New Subscription" : viewModel.name)
                    .font(.neuH3)
                    .foregroundStyle(Color.neuText)
                if let amount = viewModel.amount {
                    Text("\(amount.formatted()) / \(viewModel.billingCycle.shortName)")
                        .font(.neuCaption)
                        .foregroundStyle(Color.neuTextSecondary)
                }
            }
            Spacer()
        }
        .neuCard()
    }

    // MARK: - Category Picker

    private var categoryPicker: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingXS) {
            Text("CATEGORY")
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1.5)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: NeuDesign.spacingSM) {
                    ForEach(viewModel.categories, id: \.id) { category in
                        Button {
                            viewModel.selectedCategory = category
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: category.iconName)
                                    .font(.system(size: 12))
                                Text(category.name)
                                    .font(.spaceMono(size: 11, weight: .bold))
                            }
                            .foregroundStyle(
                                viewModel.selectedCategory?.id == category.id ? .white : Color.neuText
                            )
                            .padding(.horizontal, NeuDesign.spacingSM)
                            .padding(.vertical, NeuDesign.spacingXS + 2)
                            .background(
                                viewModel.selectedCategory?.id == category.id
                                    ? Color(hex: category.colorHex)
                                    : Color.neuSurface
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
    }

    // MARK: - Helpers

    private func pickerSection<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingXS) {
            Text(label)
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1.5)
            content()
        }
    }

    private func dateSection(label: String, date: Binding<Date>) -> some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingXS) {
            Text(label)
                .font(.neuOverline)
                .foregroundStyle(Color.neuTextSecondary)
                .tracking(1.5)
            DatePicker("", selection: date, displayedComponents: .date)
                .datePickerStyle(.compact)
                .labelsHidden()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .neuCard()
    }
}

// MARK: - Icon Picker

struct IconPickerView: View {
    @Binding var selectedIcon: String
    @Binding var selectedColor: String
    @Environment(\.dismiss) private var dismiss

    private let icons = [
        "creditcard", "creditcard.fill", "dollarsign.circle", "dollarsign.circle.fill",
        "play.rectangle.fill", "music.note", "tv", "film",
        "gamecontroller", "gamecontroller.fill", "headphones", "book.fill",
        "newspaper.fill", "cloud.fill", "lock.fill", "lock.shield.fill",
        "laptopcomputer", "desktopcomputer", "doc.text.fill", "doc.fill",
        "paintbrush.fill", "paintpalette.fill", "pencil.and.ruler.fill", "globe",
        "figure.run", "bicycle", "heart", "heart.fill",
        "leaf.fill", "brain.head.profile", "fork.knife", "cart.fill",
        "bag.fill", "car.fill", "shippingbox.fill", "house.fill",
        "phone.fill", "envelope.fill", "bubble.left.fill", "chart.line.uptrend.xyaxis",
        "textformat.abc", "number", "star.fill", "bolt.fill",
        "camera.fill", "photo", "wand.and.stars", "sparkles",
    ]

    private let colors = [
        "#4D96FF", "#FF8A50", "#6BCB77", "#FF6B6B",
        "#9B59B6", "#FFD93D", "#4ECDC4", "#000000",
    ]

    let columns = [GridItem(.adaptive(minimum: 44), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: NeuDesign.spacingMD) {
                    Text("COLOR")
                        .font(.neuOverline)
                        .foregroundStyle(Color.neuTextSecondary)
                        .tracking(1.5)

                    HStack(spacing: 12) {
                        ForEach(colors, id: \.self) { hex in
                            Button {
                                selectedColor = hex
                            } label: {
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Circle().stroke(Color.neuText, lineWidth: selectedColor == hex ? 3 : 1)
                                    )
                                    .overlay {
                                        if selectedColor == hex {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundStyle(.white)
                                        }
                                    }
                            }
                        }
                    }

                    Text("ICON")
                        .font(.neuOverline)
                        .foregroundStyle(Color.neuTextSecondary)
                        .tracking(1.5)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(icons, id: \.self) { icon in
                            Button {
                                selectedIcon = icon
                            } label: {
                                Image(systemName: icon)
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundStyle(
                                        selectedIcon == icon ? .white : Color(hex: selectedColor)
                                    )
                                    .frame(width: 44, height: 44)
                                    .background(
                                        selectedIcon == icon ? Color(hex: selectedColor) : Color(hex: selectedColor).opacity(0.1)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.neuText, lineWidth: selectedIcon == icon ? 2 : 1)
                                    )
                            }
                        }
                    }
                }
                .padding(NeuDesign.spacingMD)
            }
            .background(Color.neuBackground)
            .navigationTitle("Icon & Color")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.neuBody)
                }
            }
        }
    }
}

#Preview {
    AddSubscriptionView()
        .modelContainer(for: [
            Subscription.self,
            Category.self,
            PaymentHistory.self,
            BudgetLimit.self
        ], inMemory: true)
}
