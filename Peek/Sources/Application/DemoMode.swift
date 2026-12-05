#if DEBUG || PEEK_DEMO
import Foundation

/// Demo mode (ADR 0007): Peek shows the fictional `DemoScenario` instead of
/// the user's calendars, so every state can be checked on a Mac and captured
/// for screenshots without creating test events. Started only by the
/// `PEEK_DEMO=1` environment variable, so the command-line export contract is
/// untouched. Compiled only into Debug and test installer builds.
enum DemoMode {
    static let environmentKey = "PEEK_DEMO"
    /// Demo mode keeps its calendar, alert and menu-bar settings, mutes and
    /// hidden events here, apart from the user's own. `check-app-bundle.sh
    /// --distribution` looks for this name to prove a build has no demo mode.
    static let defaultsSuiteName = "com.peek.app.demo-mode"

    static func isRequested(_ environment: [String: String] = ProcessInfo.processInfo.environment) -> Bool {
        guard let value = environment[environmentKey]?.trimmingCharacters(in: .whitespaces).lowercased() else { return false }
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
#endif
