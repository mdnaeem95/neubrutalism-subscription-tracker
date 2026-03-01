import SwiftUI

@Observable
@MainActor
final class SettingsViewModel {
    var appTheme: AppTheme {
        didSet { UserDefaults.standard.set(appTheme.rawValue, forKey: AppConstants.UserDefaultsKeys.appTheme) }
    }

    var defaultReminderDays: Int {
        didSet { UserDefaults.standard.set(defaultReminderDays, forKey: AppConstants.UserDefaultsKeys.defaultReminderDays) }
    }

    var isPro: Bool { EntitlementService.shared.isPro }

    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    init() {
        let themeRaw = UserDefaults.standard.string(forKey: AppConstants.UserDefaultsKeys.appTheme) ?? "system"
        self.appTheme = AppTheme(rawValue: themeRaw) ?? .system

        let days = UserDefaults.standard.integer(forKey: AppConstants.UserDefaultsKeys.defaultReminderDays)
        self.defaultReminderDays = days > 0 ? days : AppConstants.defaultReminderDaysBefore
    }
}
