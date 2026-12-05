import EventKit
import Foundation

enum NotificationSchedulingResult: Equatable {
    case scheduled
    case disabled
    case authorizationRequired
    case failed
}

protocol NotificationScheduling: AnyObject {
    func requestPermission(completion: @escaping (Bool) -> Void)
    func checkPermission(completion: @escaping (Bool) -> Void)
    func clearAllPendingNotifications()
    func scheduleNotifications(
        for events: [EKEvent],
        timing: NotificationTiming,
        completion: @escaping (NotificationSchedulingResult) -> Void
    )
}

extension NotificationManager: NotificationScheduling {}

struct AppEnvironment {
    let calendarManager: CalendarManager
    let notificationScheduler: any NotificationScheduling

    static func live() -> AppEnvironment {
        #if DEBUG || PEEK_DEMO
        if DemoMode.isRequested(), let demo = demo() {
            return demo
        }
        #endif
        return AppEnvironment(
            calendarManager: CalendarManager(
                eventStore: EventKitCalendarEventStore(),
                preferencesStore: UserDefaults.standard
            ),
            notificationScheduler: NotificationManager.shared
        )
    }

    #if DEBUG || PEEK_DEMO
    /// Demo mode (ADR 0007): fictional calendars and context file, and demo
    /// settings kept apart from the user's. Real notifications are scheduled,
    /// so reminders and alerts can be checked.
    static func demo(scenario: DemoScenario = .make()) -> AppEnvironment? {
        guard let defaults = DemoMode.makeDefaults() else { return nil }
        let store = DemoCalendarEventStore(scenario: scenario)
        ContextFolderStore.replaceShared(with: ContextFolderStore(defaults: defaults, fixedFile: store.contextFile))
        return AppEnvironment(
            calendarManager: CalendarManager(eventStore: store, preferencesStore: defaults),
            notificationScheduler: NotificationManager.shared
        )
    }
    #endif
}
