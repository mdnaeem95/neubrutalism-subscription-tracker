import SwiftUI
import SwiftData
import StoreKit

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SettingsViewModel()
    @State private var showPaywall = false
    @State private var showAnalytics = false
    @State private var csvExportURL: URL?
    @State private var showExportShare = false

    var body: some View {
        ScrollView {
            VStack(spacing: NeuDesign.spacingMD) {
                header
                generalSection
                notificationsSection
                proSection
                aboutSection
                #if DEBUG
                debugSection
                #endif
            }
            .padding(.horizontal, NeuDesign.spacingMD)
            .padding(.bottom, 100)
        }
        .background(Color.neuBackground)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .sheet(isPresented: $showAnalytics) {
            AnalyticsView()
        }
        .sheet(isPresented: $showExportShare) {
            if let url = csvExportURL {
                ShareSheet(items: [url])
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Settings")
                .font(.neuH1)
                .foregroundStyle(Color.neuText)
            Spacer()
        }
        .padding(.top, NeuDesign.spacingSM)
    }

    // MARK: - General

    private var generalSection: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            sectionTitle("GENERAL")

            // Appearance
            NeuCard {
                HStack {
                    Label("Appearance", systemImage: "paintbrush")
                        .font(.neuBody)
                        .foregroundStyle(Color.neuText)
                    Spacer()
                    Picker("", selection: $viewModel.appTheme) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            Text(theme.displayName).tag(theme)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 200)
                }
            }
        }
    }

    // MARK: - Notifications

    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            sectionTitle("NOTIFICATIONS")

            NeuCard {
                HStack {
                    Label("Default Reminder", systemImage: "bell")
                        .font(.neuBody)
                        .foregroundStyle(Color.neuText)
                    Spacer()
                    Picker("", selection: $viewModel.defaultReminderDays) {
                        Text("1 day").tag(1)
                        Text("2 days").tag(2)
                        Text("3 days").tag(3)
                        Text("5 days").tag(5)
                        Text("7 days").tag(7)
                    }
                    .pickerStyle(.menu)
                    .font(.neuBody)
                }
            }
        }
    }

    // MARK: - Pro

    private var proSection: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            sectionTitle("SUBTRACK PRO")

            if viewModel.isPro {
                NeuCard(backgroundColor: .neuAccent) {
                    HStack {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Pro Active")
                                .font(.neuH3)
                                .foregroundStyle(.white)
                            Text("All features unlocked")
                                .font(.neuCaption)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        Spacer()
                    }
                }

                settingsRow(icon: "chart.bar", title: "Analytics") { showAnalytics = true }
                settingsRow(icon: "square.and.arrow.up", title: "Export CSV") { exportCSV() }
            } else {
                Button { showPaywall = true } label: {
                    NeuCard(backgroundColor: .neuPrimary) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Go Pro")
                                    .font(.neuH3)
                                    .foregroundStyle(.white)
                                Text("Unlimited subs, analytics, widgets & more")
                                    .font(.neuCaption)
                                    .foregroundStyle(.white.opacity(0.8))
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                }

                settingsRow(icon: "chart.bar", title: "Analytics", proLabel: true) {
                    showPaywall = true
                }
                settingsRow(icon: "square.and.arrow.up", title: "Export CSV", proLabel: true) { showPaywall = true }
                settingsRow(icon: "paintpalette", title: "Custom Themes", proLabel: true) { showPaywall = true }
                settingsRow(icon: "rectangle.grid.1x2", title: "Home Widget", proLabel: true) { showPaywall = true }
            }

            settingsRow(icon: "arrow.clockwise", title: "Restore Purchases") {
                Task {
                    _ = try? await EntitlementService.shared.restorePurchases()
                }
            }
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            sectionTitle("ABOUT")

            settingsRow(icon: "star", title: "Rate App") {
                if let scene = UIApplication.shared.connectedScenes
                    .compactMap({ $0 as? UIWindowScene }).first {
                    SKStoreReviewController.requestReview(in: scene)
                }
            }

            settingsRow(icon: "square.and.arrow.up", title: "Share App") {
                // Handled by ShareLink in production
            }

            NeuCard {
                HStack {
                    Label("Version", systemImage: "info.circle")
                        .font(.neuBody)
                        .foregroundStyle(Color.neuText)
                    Spacer()
                    Text(viewModel.appVersion)
                        .font(.neuCaption)
                        .foregroundStyle(Color.neuTextSecondary)
                }
            }

            Link(destination: URL(string: "https://neubrut-website.vercel.app/legal/privacy-subtrack")!) {
                NeuCard {
                    HStack {
                        Label("Privacy Policy", systemImage: "lock.shield")
                            .font(.neuBody)
                            .foregroundStyle(Color.neuText)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.neuTextSecondary)
                    }
                }
            }

            Link(destination: URL(string: "https://neubrut-website.vercel.app/legal/privacy-subtrack")!) {
                NeuCard {
                    HStack {
                        Label("Terms of Use", systemImage: "doc.text")
                            .font(.neuBody)
                            .foregroundStyle(Color.neuText)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.neuTextSecondary)
                    }
                }
            }
        }
    }

    // MARK: - Debug

    #if DEBUG
    private var debugSection: some View {
        VStack(alignment: .leading, spacing: NeuDesign.spacingSM) {
            sectionTitle("DEBUG")

            NeuCard(backgroundColor: .neuWarning.opacity(0.15)) {
                HStack {
                    Label("Override Pro", systemImage: "hammer")
                        .font(.neuBody)
                        .foregroundStyle(Color.neuText)
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { EntitlementService.shared.debugOverridePro ?? false },
                        set: { EntitlementService.shared.debugOverridePro = $0 }
                    ))
                    .tint(Color.neuAccent)
                }
            }
        }
    }
    #endif

    // MARK: - Helpers

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.neuOverline)
            .foregroundStyle(Color.neuTextSecondary)
            .tracking(1.5)
    }

    private func exportCSV() {
        do {
            let repo = SubscriptionRepository(modelContext: modelContext)
            let subscriptions = try repo.fetchAll()
            let url = try CSVExportService.shared.exportSubscriptions(subscriptions)
            csvExportURL = url
            showExportShare = true
            HapticManager.success()
        } catch {
            HapticManager.warning()
        }
    }

    private func settingsRow(icon: String, title: String, proLabel: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            NeuCard {
                HStack {
                    Label(title, systemImage: icon)
                        .font(.neuBody)
                        .foregroundStyle(Color.neuText)
                    Spacer()
                    if proLabel {
                        NeuTag(text: "PRO", color: .neuPrimary)
                    }
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.neuTextSecondary)
                }
            }
        }
    }
}

// MARK: - Share Sheet

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    SettingsView()
}
