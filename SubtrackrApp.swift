import SwiftUI
import SwiftData
import RevenueCat
import GoogleMobileAds

@main
struct SubtrackrApp: App {
    @AppStorage(AppConstants.UserDefaultsKeys.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @AppStorage(AppConstants.UserDefaultsKeys.appTheme) private var appThemeRaw = "system"
    @State private var showSplash = true

    let modelContainer: ModelContainer

    private var appTheme: AppTheme {
        AppTheme(rawValue: appThemeRaw) ?? .system
    }

    init() {
        #if DEBUG
        Purchases.logLevel = .debug
        #endif
        Purchases.configure(withAPIKey: "your_revenuecat_public_api_key")
        GADMobileAds.sharedInstance().start(completionHandler: nil)

        do {
            modelContainer = try SharedModelContainer.create()
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                Group {
                    if hasCompletedOnboarding {
                        ContentView()
                    } else {
                        OnboardingView {
                            withAnimation {
                                hasCompletedOnboarding = true
                            }
                        }
                    }
                }
                .opacity(showSplash ? 0 : 1)

                if showSplash {
                    SplashScreenView {
                        withAnimation(.easeOut(duration: 0.3)) {
                            showSplash = false
                        }
                    }
                    .transition(.opacity)
                }
            }
            .preferredColorScheme(appTheme.colorScheme)
        }
        .modelContainer(modelContainer)
    }
}
