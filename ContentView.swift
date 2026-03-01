import SwiftUI
import SwiftData
import WidgetKit

struct ContentView: View {
    @State private var selectedTab: TabItem = .home
    @State private var showAddSubscription = false
    @State private var refreshID = UUID()
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                        .id(refreshID)
                case .subscriptions:
                    SubscriptionListView()
                        .id(refreshID)
                case .add:
                    Color.clear
                case .calendar:
                    CalendarView()
                        .id(refreshID)
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 0) {
                NeuAdBanner()
                NeuTabBar(selectedTab: Binding(
                get: { selectedTab },
                set: { newTab in
                    if newTab == .add {
                        showAddSubscription = true
                    } else {
                        selectedTab = newTab
                    }
                }
            ))
            }
        }
        .background(Color.neuBackground)
        .ignoresSafeArea(.keyboard)
        .sheet(isPresented: $showAddSubscription, onDismiss: {
            refreshID = UUID()
            WidgetCenter.shared.reloadAllTimelines()
            Task {
                let repo = SubscriptionRepository(modelContext: modelContext)
                await NotificationService.shared.refreshRetentionNotifications(using: repo)
            }
        }) {
            AddSubscriptionView()
        }
        .task {
            let catRepo = CategoryRepository(modelContext: modelContext)
            try? catRepo.seedDefaults()

            let subRepo = SubscriptionRepository(modelContext: modelContext)
            await NotificationService.shared.refreshRetentionNotifications(using: subRepo)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task {
                    let repo = SubscriptionRepository(modelContext: modelContext)
                    await NotificationService.shared.refreshRetentionNotifications(using: repo)
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            Subscription.self,
            Category.self,
            PaymentHistory.self,
            BudgetLimit.self
        ], inMemory: true)
}
