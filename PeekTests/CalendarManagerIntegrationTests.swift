import XCTest
import EventKit
import Combine
@testable import Peek

final class CalendarManagerIntegrationTests: XCTestCase {
    private var eventStore: FakeCalendarEventStore!
    private var notificationScheduler: FakeNotificationScheduler!
    private var calendarManager: CalendarManager!
    private var preferencesSuiteName: String!

    override func setUp() {
        super.setUp()
        // Use an isolated UserDefaults suite so the host app or previous runs cannot
        // pollute the test's calendar-selection state.
        preferencesSuiteName = "com.peek.app.tests.\(UUID().uuidString)"
        let preferencesStore = UserDefaults(suiteName: preferencesSuiteName)!
        eventStore = FakeCalendarEventStore()
        notificationScheduler = FakeNotificationScheduler()
        calendarManager = CalendarManager(
            eventStore: eventStore,
            preferencesStore: preferencesStore
        )
    }

    override func tearDown() {
        calendarManager.stopObservingChanges()
        calendarManager = nil
        notificationScheduler = nil
        eventStore = nil
        if let suiteName = preferencesSuiteName {
            TestDefaults.remove(suiteName)
            preferencesSuiteName = nil
        }
        super.tearDown()
    }

    // MARK: - Authorization

    func testRequestAccessUpdatesHasCalendarAccessWhenGranted() {
        eventStore.requestAccessResult = (granted: true, error: nil)
        eventStore.requestFullAccessResult = (granted: true, error: nil)

        let expectation = self.expectation(description: "access granted")
        var cancellable: AnyCancellable?
        cancellable = calendarManager.$hasCalendarAccess
            .dropFirst()
            .sink { isGranted in
                XCTAssertTrue(isGranted)
                cancellable?.cancel()
                expectation.fulfill()
            }

        calendarManager.requestAccess { granted, error in
            XCTAssertTrue(granted)
            XCTAssertNil(error)
        }

        waitForExpectations(timeout: 1)
    }

    func testRequestAccessUpdatesHasCalendarAccessWhenDenied() {
        eventStore.requestAccessResult = (granted: false, error: nil)

        let expectation = self.expectation(description: "access denied")
        var cancellable: AnyCancellable?
        cancellable = calendarManager.$hasCalendarAccess
            .dropFirst()
            .sink { isGranted in
                XCTAssertFalse(isGranted)
                cancellable?.cancel()
                expectation.fulfill()
            }

        calendarManager.requestAccess { granted, error in
            XCTAssertFalse(granted)
            XCTAssertNil(error)
        }

        waitForExpectations(timeout: 1)
    }

    func testRefreshAuthorizationStatusReflectsFakeAuthorizedAccess() {
        eventStore.authorizationStatus = .authorized

        let granted = calendarManager.refreshAuthorizationStatus()

        XCTAssertTrue(granted)
        XCTAssertTrue(calendarManager.hasCalendarAccess)
    }

    func testRefreshAuthorizationStatusReflectsFakeFullAccess() throws {
        guard #available(macOS 14.0, *) else {
            throw XCTSkip("Full Access authorization status requires macOS 14 or later.")
        }

        eventStore.authorizationStatus = .fullAccess

        let granted = calendarManager.refreshAuthorizationStatus()

        XCTAssertTrue(granted)
        XCTAssertTrue(calendarManager.hasCalendarAccess)
    }

    func testRefreshAuthorizationStatusReflectsFakeDeniedAccess() {
        eventStore.authorizationStatus = .denied

        let granted = calendarManager.refreshAuthorizationStatus()

        XCTAssertFalse(granted)
        XCTAssertFalse(calendarManager.hasCalendarAccess)
    }

    // MARK: - Refresh

    func testCalendarRefreshFailureIsDistinctFromEmptyAgendaAndClearsOnRetry() {
        eventStore.addCalendar(title: "Work")
        eventStore.eventsError = NSError(domain: "PeekTests", code: 1)
        calendarManager.hasCalendarAccess = true

        let failed = expectation(description: "calendar refresh failed")
        calendarManager.fetchNextEvent { event in
            XCTAssertNil(event)
            XCTAssertTrue(self.calendarManager.upcomingEvents.isEmpty)
            XCTAssertEqual(self.calendarManager.refreshState, .failed)
            failed.fulfill()
        }
        XCTAssertEqual(calendarManager.refreshState, .loading)
        wait(for: [failed], timeout: 1)

        eventStore.eventsError = nil
        let recovered = expectation(description: "calendar refresh succeeded with an empty agenda")
        calendarManager.fetchNextEvent { event in
            XCTAssertNil(event)
            XCTAssertTrue(self.calendarManager.upcomingEvents.isEmpty)
            XCTAssertEqual(self.calendarManager.refreshState, .ready)
            recovered.fulfill()
        }
        wait(for: [recovered], timeout: 1)
    }

    func testNoCalendarsWithAccessIsAFailedRefreshUntilOneAppears() {
        calendarManager.hasCalendarAccess = true

        let failed = expectation(description: "empty calendar list")
        calendarManager.fetchNextEvent { event in
            XCTAssertNil(event)
            XCTAssertEqual(self.calendarManager.refreshState, .failed)
            failed.fulfill()
        }
        wait(for: [failed], timeout: 1)

        eventStore.addCalendar(title: "Work")
        let recovered = expectation(description: "calendar list is back")
        calendarManager.fetchNextEvent { _ in
            XCTAssertEqual(self.calendarManager.refreshState, .ready)
            recovered.fulfill()
        }
        wait(for: [recovered], timeout: 1)
    }

    func testRemindersAreKeptUntilTheCalendarIsReadAgain() {
        for state in [CalendarManager.RefreshState.waiting, .loading, .failed] {
            XCTAssertTrue(ReminderReschedulePolicy.keepsScheduledReminders(refreshState: state, timing: .fifteenMinutes))
            XCTAssertFalse(ReminderReschedulePolicy.keepsScheduledReminders(refreshState: state, timing: .none))
        }
        XCTAssertFalse(ReminderReschedulePolicy.keepsScheduledReminders(refreshState: .ready, timing: .fifteenMinutes))
    }

    func testMenuBarDoesNotClaimAnEmptyAgendaAfterAFailedRefresh() {
        let content = StatusBarContentBuilder.refreshFailed()

        XCTAssertNotEqual(content.title, NSLocalizedString("No upcoming events", comment: ""))
        XCTAssertFalse(content.title.isEmpty)
        XCTAssertEqual(content.urgency, .normal)
        XCTAssertEqual(content.phase, .calm)
    }

    func testTurningOffEveryCalendarIsAnEmptyAgendaNotAFailure() {
        let calendar = eventStore.addCalendar(title: "Work")
        calendarManager.loadEnabledCalendars()
        calendarManager.enabledCalendarIDs = [calendar.calendarIdentifier]
        calendarManager.toggleCalendar(calendar.calendarIdentifier)
        calendarManager.hasCalendarAccess = true

        let done = expectation(description: "no calendar selected")
        calendarManager.fetchNextEvent { event in
            XCTAssertNil(event)
            XCTAssertEqual(self.calendarManager.refreshState, .ready)
            done.fulfill()
        }
        wait(for: [done], timeout: 1)
    }

    func testFetchNextEventReturnsNextEventFromFakeStore() {
        let calendar = eventStore.addCalendar(title: "Work")
        let now = Date()
        let sooner = eventStore.addEvent(
            title: "Sooner",
            startDate: now.addingTimeInterval(60),
            endDate: now.addingTimeInterval(120),
            calendar: calendar
        )
        let later = eventStore.addEvent(
            title: "Later",
            startDate: now.addingTimeInterval(3600),
            endDate: now.addingTimeInterval(7200),
            calendar: calendar
        )

        let expectation = self.expectation(description: "fetch completed")
        calendarManager.hasCalendarAccess = true
        calendarManager.fetchNextEvent { event in
            XCTAssertEqual(event?.title, sooner.title)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1)

        XCTAssertEqual(calendarManager.upcomingEvents.map(\.title), [sooner.title, later.title])
    }

    func testFetchNextEventUsesAllCalendarsWhenNoCustomSelection() {
        let workCalendar = eventStore.addCalendar(title: "Work")
        let personalCalendar = eventStore.addCalendar(title: "Personal")
        let now = Date()
        let workEvent = eventStore.addEvent(
            title: "Work Event",
            startDate: now.addingTimeInterval(60),
            endDate: now.addingTimeInterval(120),
            calendar: workCalendar
        )
        let personalEvent = eventStore.addEvent(
            title: "Personal Event",
            startDate: now.addingTimeInterval(120),
            endDate: now.addingTimeInterval(180),
            calendar: personalCalendar
        )

        calendarManager.hasCalendarAccess = true

        let expectation = self.expectation(description: "fetch completed")
        calendarManager.fetchNextEvent { event in
            XCTAssertEqual(event?.title, workEvent.title)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1)

        XCTAssertEqual(calendarManager.upcomingEvents.map(\.title), [workEvent.title, personalEvent.title])
    }

    func testFetchNextEventReturnsNoEventsWhenCustomSelectionIsEmpty() {
        let calendar = eventStore.addCalendar(title: "Work")
        let now = Date()
        eventStore.addEvent(
            title: "Work Event",
            startDate: now.addingTimeInterval(60),
            endDate: now.addingTimeInterval(120),
            calendar: calendar
        )

        // Seed an isolated preferences store so the manager treats the empty
        // enabled-calendar set as a deliberate custom selection.
        let suiteName = "com.peek.app.tests.empty-selection"
        let preferencesStore = UserDefaults(suiteName: suiteName)!
        preferencesStore.set([], forKey: "enabledCalendarIDs")
        preferencesStore.removeObject(forKey: "hasCustomCalendarSelection")
        let configuredManager = CalendarManager(
            eventStore: eventStore,
            preferencesStore: preferencesStore
        )
        configuredManager.hasCalendarAccess = true

        let expectation = self.expectation(description: "fetch completed")
        configuredManager.fetchNextEvent { event in
            XCTAssertNil(event)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1)

        XCTAssertTrue(configuredManager.upcomingEvents.isEmpty)
        TestDefaults.remove(suiteName)
    }

    func testFetchNextEventFiltersAllDayEvents() {
        let calendar = eventStore.addCalendar(title: "Work")
        let now = Date()
        eventStore.addEvent(
            title: "All Day",
            startDate: now.addingTimeInterval(60),
            endDate: now.addingTimeInterval(120),
            calendar: calendar,
            isAllDay: true
        )
        let normalEvent = eventStore.addEvent(
            title: "Normal",
            startDate: now.addingTimeInterval(60),
            endDate: now.addingTimeInterval(120),
            calendar: calendar
        )

        calendarManager.hasCalendarAccess = true
        calendarManager.hideAllDayEvents = true

        let expectation = self.expectation(description: "fetch completed")
        calendarManager.fetchNextEvent { event in
            XCTAssertEqual(event?.title, normalEvent.title)
            expectation.fulfill()
        }
        waitForExpectations(timeout: 1)

        XCTAssertEqual(calendarManager.upcomingEvents.map(\.title), [normalEvent.title])
    }

    func testEventStoreChangedNotificationTriggersRefresh() {
        let calendar = eventStore.addCalendar(title: "Work")
        let now = Date()
        calendarManager.hasCalendarAccess = true

        let refreshExpectation = self.expectation(description: "refresh after change")
        calendarManager.startObservingChanges { [weak self] in
            self?.calendarManager.fetchNextEvent { _ in
                refreshExpectation.fulfill()
            }
        }

        eventStore.addEvent(
            title: "New Event",
            startDate: now.addingTimeInterval(60),
            endDate: now.addingTimeInterval(120),
            calendar: calendar
        )
        NotificationCenter.default.post(
            name: .EKEventStoreChanged,
            object: eventStore.notificationObject
        )

        waitForExpectations(timeout: 1)
        XCTAssertEqual(calendarManager.upcomingEvents.map(\.title), ["New Event"])
    }

    func testEventStoreChangedNotificationDeliversHandlerOnMainThread() {
        let handlerExpectation = expectation(description: "change handler delivered")
        calendarManager.startObservingChanges {
            XCTAssertTrue(Thread.isMainThread)
            handlerExpectation.fulfill()
        }

        DispatchQueue.global(qos: .userInitiated).async { [eventStore] in
            NotificationCenter.default.post(
                name: .EKEventStoreChanged,
                object: eventStore?.notificationObject
            )
        }

        waitForExpectations(timeout: 1)
    }

    // MARK: - Notifications

    func testFakeNotificationSchedulerRecordsScheduleCalls() {
        let calendar = eventStore.addCalendar(title: "Work")
        let now = Date()
        let event = eventStore.addEvent(
            title: "Meeting",
            startDate: now.addingTimeInterval(600),
            endDate: now.addingTimeInterval(1200),
            calendar: calendar
        )

        let expectation = expectation(description: "schedule completion")
        notificationScheduler.scheduleNotifications(for: [event], timing: .fifteenMinutes) { result in
            XCTAssertEqual(result, .scheduled)
            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
        XCTAssertEqual(notificationScheduler.scheduledEvents.map(\.title), [event.title])
        XCTAssertEqual(notificationScheduler.lastTiming, .fifteenMinutes)
    }

    func testFakeNotificationSchedulerReportsSchedulingFailure() {
        notificationScheduler.schedulingResult = .failed

        let expectation = expectation(description: "failed schedule completion")
        notificationScheduler.scheduleNotifications(for: [], timing: .fifteenMinutes) { result in
            XCTAssertEqual(result, .failed)
            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }

    func testFakeNotificationSchedulerRecordsPermissionRequest() {
        notificationScheduler.permissionGranted = true

        let expectation = self.expectation(description: "permission request")
        notificationScheduler.requestPermission { granted in
            XCTAssertTrue(granted)
            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
        XCTAssertTrue(notificationScheduler.requestedPermission)
    }
}
