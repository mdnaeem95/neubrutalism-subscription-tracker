import SwiftUI
import RevenueCat

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = PaywallViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: NeuDesign.spacingMD) {
                    heroSection
                    featureComparison
                    pricingCards
                    ctaButton
                    restoreButton
                    legalText
                }
                .padding(.horizontal, NeuDesign.spacingMD)
                .padding(.bottom, NeuDesign.spacingXL)
            }
            .background(Color.neuBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color.neuText)
                    }
                }
            }
        }
        .task {
            await viewModel.loadOfferings()
        }
        .onChange(of: viewModel.purchaseSuccess) { _, success in
            if success { dismiss() }
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: NeuDesign.spacingSM) {
            Image(systemName: "star.fill")
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(Color.neuPrimary)

            Text("Go Pro")
                .font(.neuDisplay)
                .foregroundStyle(Color.neuText)

            Text("Unlock the full SubTrack experience")
                .font(.neuBody)
                .foregroundStyle(Color.neuTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, NeuDesign.spacingMD)
    }

    // MARK: - Feature Comparison

    private var featureComparison: some View {
        NeuCard {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("FEATURE")
                        .font(.neuOverline)
                        .foregroundStyle(Color.neuTextSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("FREE")
                        .font(.neuOverline)
                        .foregroundStyle(Color.neuTextSecondary)
                        .frame(width: 50)
                    Text("PRO")
                        .font(.neuOverline)
                        .foregroundStyle(Color.neuPrimary)
                        .frame(width: 50)
                }
                .padding(.bottom, NeuDesign.spacingSM)

                Divider()

                featureRow("Subscriptions", free: "8 max", pro: true)
                featureRow("Renewal Reminders", free: true, pro: true)
                featureRow("Calendar View", free: true, pro: true)
                featureRow("Templates", free: true, pro: true)
                featureRow("Analytics Charts", free: false, pro: true)
                featureRow("Budget Tracking", free: false, pro: true)
                featureRow("CSV Export", free: false, pro: true)
                featureRow("Home Widget", free: false, pro: true)
                featureRow("Custom Themes", free: false, pro: true)
                featureRow("Ad-Free", free: false, pro: true)
            }
        }
    }

    private func featureRow(_ name: String, free: Any, pro: Any) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(name)
                    .font(.neuCaption)
                    .foregroundStyle(Color.neuText)
                    .frame(maxWidth: .infinity, alignment: .leading)

                featureIcon(free)
                    .frame(width: 50)

                featureIcon(pro)
                    .frame(width: 50)
            }
            .padding(.vertical, NeuDesign.spacingSM)

            Divider()
        }
    }

    @ViewBuilder
    private func featureIcon(_ value: Any) -> some View {
        if let boolVal = value as? Bool {
            Image(systemName: boolVal ? "checkmark" : "xmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(boolVal ? Color.neuAccent : Color.neuDanger)
        } else if let strVal = value as? String {
            Text(strVal)
                .font(.spaceMono(size: 10, weight: .bold))
                .foregroundStyle(Color.neuTextSecondary)
        }
    }

    // MARK: - Pricing Cards

    private var pricingCards: some View {
        HStack(spacing: NeuDesign.spacingSM) {
            // Monthly
            pricingCard(
                title: "MONTHLY",
                price: viewModel.monthlyPrice,
                subtitle: "per month",
                isSelected: viewModel.selectedTier == .monthly,
                badge: nil
            ) {
                viewModel.selectedTier = .monthly
            }

            // Annual
            pricingCard(
                title: "ANNUAL",
                price: viewModel.annualPrice,
                subtitle: "\(viewModel.annualMonthlyEquivalent)/mo",
                isSelected: viewModel.selectedTier == .annual,
                badge: "SAVE 44%"
            ) {
                viewModel.selectedTier = .annual
            }
        }
    }

    private func pricingCard(
        title: String,
        price: String,
        subtitle: String,
        isSelected: Bool,
        badge: String?,
        onTap: @escaping () -> Void
    ) -> some View {
        Button(action: onTap) {
            VStack(spacing: NeuDesign.spacingSM) {
                if let badge {
                    NeuTag(text: badge, color: isSelected ? .white : .neuAccent, textColor: isSelected ? .neuPrimary : .white)
                } else {
                    Text(" ")
                        .font(.neuCaption)
                        .padding(.horizontal, NeuDesign.spacingSM)
                        .padding(.vertical, 4)
                        .hidden()
                }

                Text(title)
                    .font(.neuOverline)
                    .foregroundStyle(isSelected ? Color.white.opacity(0.8) : Color.neuTextSecondary)
                    .tracking(1.5)

                Text(price)
                    .font(.neuDisplay)
                    .foregroundStyle(isSelected ? .white : Color.neuPrimary)

                Text(subtitle)
                    .font(.neuCaption)
                    .foregroundStyle(isSelected ? Color.white.opacity(0.8) : Color.neuTextSecondary)
            }
            .frame(maxWidth: .infinity)
            .neuCard(backgroundColor: isSelected ? Color.neuPrimary : .neuBackground)
        }
    }

    // MARK: - CTA

    private var ctaButton: some View {
        Button {
            Task { _ = await viewModel.purchase() }
        } label: {
            if viewModel.isPurchasing {
                ProgressView()
                    .tint(.white)
            } else {
                Text("Go Pro")
            }
        }
        .neuButtonStyle(.primary)
        .disabled(viewModel.isPurchasing || viewModel.selectedPackage == nil)

        // Error message
    }

    private var restoreButton: some View {
        VStack(spacing: NeuDesign.spacingSM) {
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.neuCaption)
                    .foregroundStyle(Color.neuDanger)
                    .multilineTextAlignment(.center)
            }

            Button {
                Task { _ = await viewModel.restore() }
            } label: {
                Text(viewModel.isRestoring ? "Restoring..." : "Restore Purchases")
                    .font(.neuCaption)
                    .foregroundStyle(Color.neuSecondary)
            }
            .disabled(viewModel.isRestoring)
        }
    }

    private var legalText: some View {
        VStack(spacing: NeuDesign.spacingSM) {
            Text("Prices shown in USD. Actual charge may vary by region. Auto-renewable subscription. Cancel anytime in Settings > Apple ID > Subscriptions. Payment charged to Apple ID at confirmation of purchase.")
                .font(.spaceMono(size: 10))
                .foregroundStyle(Color.neuTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, NeuDesign.spacingMD)

            HStack(spacing: NeuDesign.spacingMD) {
                Link("Privacy Policy", destination: URL(string: "https://neubrut-website.vercel.app/legal/privacy-subtrack")!)
                    .font(.spaceMono(size: 10))
                    .foregroundStyle(Color.neuSecondary)

                Link("Terms of Use", destination: URL(string: "https://neubrut-website.vercel.app/legal/privacy-subtrack")!)
                    .font(.spaceMono(size: 10))
                    .foregroundStyle(Color.neuSecondary)
            }
        }
    }
}

#Preview {
    PaywallView()
}
