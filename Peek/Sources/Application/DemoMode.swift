#if DEBUG || PEEK_DEMO
import EventKit
import Foundation

/// Demo mode (ADR 0007): Peek shows the fictional `DemoScenario` instead of
/// the user's calendars, so every state can be checked on a Mac and captured
/// for screenshots without creating test events. Started only by the
/// `PEEK_DEMO=1` environment variable, so the command-line export contract is
/// untouched. Compiled only into Debug and test installer builds.
enum DemoMode {
    static let environmentKey = "PEEK_DEMO"
    static let notificationsKey = "PEEK_DEMO_NOTIFICATIONS"
    /// Demo mode keeps its calendar, alert and menu-bar settings, mutes and
    /// hidden events here, apart from the user's own. `check-app-bundle.sh
    /// --distribution` looks for this name to prove a build has no demo mode.
    static let defaultsSuiteName = "com.peek.app.demo-mode"

    static func isRequested(_ environment: [String: String] = ProcessInfo.processInfo.environment) -> Bool {
        isEnabled(environment[environmentKey])
    }

    static func usesSystemNotifications(_ environment: [String: String] = ProcessInfo.processInfo.environment) -> Bool {
        isRequested(environment) && isEnabled(environment[notificationsKey])
    }

    private static func isEnabled(_ setting: String?) -> Bool {
        guard let value = setting?.trimmingCharacters(in: .whitespaces).lowercased() else { return false }
        return ["1", "true", "yes"].contains(value)
    }

    /// The demo's own settings, starting past onboarding with reminders on.
    static func makeDefaults(suiteName: String = defaultsSuiteName) -> UserDefaults? {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return nil }
        defaults.register(defaults: [
            "hasCompletedOnboarding": true,
            "notificationsEnabled": true
        ])
        return defaults
    }
}

/// Demo alert visuals still run while the notification queue stays untouched.
final class DemoNotificationScheduler: NotificationScheduling {
    func requestPermission(completion: @escaping (Bool) -> Void) { completion(true) }
    func checkPermission(completion: @escaping (Bool) -> Void) { completion(true) }
    func clearAllPendingNotifications() {}

    func scheduleNotifications(
        for events: [EKEvent],
        timing: NotificationTiming,
        completion: @escaping (NotificationSchedulingResult) -> Void
    ) {
        completion(.disabled)
    }
}
#endif
