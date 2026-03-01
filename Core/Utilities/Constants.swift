import Foundation

enum AppConstants {
    static let freeSubscriptionLimit = 8
    static let defaultReminderDaysBefore = 3
    static let maxSubscriptionNameLength = 100
    static let maxAmount: Decimal = 99999.99
    static let maxYearsInPast = 5

    enum RevenueCat {
        static let entitlementID = "premium"
        static let offeringID = "default"
        static let monthlyProductID = "subtrackr_pro_monthly"
        static let annualProductID = "subtrackr_pro_annual"
    }

    enum AdMob {
        static var bannerAdUnitID: String {
            #if DEBUG
            "ca-app-pub-3940256099942544/2934735716"
            #else
            "your_production_ad_unit_id"
            #endif
        }
    }

    enum AppGroup {
        static let identifier = "group.com.neubrutalism.subtrackr"
    }

    enum NotificationIdentifiers {
        static let monthlySummary = "monthly-summary"
        static let weeklyDigest = "weekly-digest"
    }

    enum UserDefaultsKeys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let selectedCurrencyCode = "selectedCurrencyCode"
        static let defaultReminderDays = "defaultReminderDays"
        static let appTheme = "appTheme"
        static let selectedProTheme = "selectedProTheme"
    }
}
