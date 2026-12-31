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

    private static let demoDefaults: UserDefaults? = {
        #if DEBUG || PEEK_DEMO
        if DemoMode.isRequested() {
            guard let defaults = DemoMode.makeDefaults() else {
                preconditionFailure("Could not initialize Peek demo preferences")
            }
            return defaults
        }
        #endif
        return nil
    }()

    static var usesDemoData: Bool { demoDefaults != nil }
    static var preferences: UserDefaults { demoDefaults ?? .standard }

    static func makeBriefService(isolatedDefaults: UserDefaults? = demoDefaults) -> MeetingBriefService {
        if let defaults = isolatedDefaults {
            return MeetingBriefService(defaults: defaults, cache: BriefCacheStore(fileURL: nil), cloud: nil)
        }
        return MeetingBriefService()
    }

    static func live() -> AppEnvironment {
        #if DEBUG || PEEK_DEMO
        if let defaults = demoDefaults {
            return demo(defaults: defaults)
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
    /// Settings stay apart from the user's. A clean test account can opt in to
    /// the real notification queue to check delivery.
    private static func demo(defaults: UserDefaults, scenario: DemoScenario = .make()) -> AppEnvironment {
        let store = DemoCalendarEventStore(scenario: scenario)
        ContextFolderStore.replaceShared(with: ContextFolderStore(defaults: defaults, fixedFile: store.contextFile))
        return AppEnvironment(
            calendarManager: CalendarManager(eventStore: store, preferencesStore: defaults, usesDemoData: true),
            notificationScheduler: DemoMode.usesSystemNotifications()
                ? NotificationManager.shared : DemoNotificationScheduler()
        )
    }
    #endif
}
