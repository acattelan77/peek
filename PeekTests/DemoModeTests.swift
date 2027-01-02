#if DEBUG || PEEK_DEMO
import XCTest
import EventKit
@testable import Peek

final class DemoModeTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_000_000) // A fixed instant; the scenario is relative to it.
    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Rome") ?? .current
        return calendar
    }()

    private var scenario: DemoScenario { DemoScenario.make(now: now, calendar: calendar) }

    private func event(_ key: String, in store: DemoCalendarEventStore) throws -> EKEvent {
        let title = try XCTUnwrap(scenario.events.first { $0.key == key }).title
        return try XCTUnwrap(store.storedEvents.first { $0.title == title && $0.calendarItemIdentifier == "demo-\(key)" })
    }

    // MARK: Activation

    func testOnlyTheEnvironmentVariableStartsDemoMode() {
        XCTAssertFalse(DemoMode.isRequested([:]))
        XCTAssertFalse(DemoMode.isRequested(["PEEK_DEMO": "0"]))
        XCTAssertTrue(DemoMode.isRequested(["PEEK_DEMO": "1"]))
        XCTAssertTrue(DemoMode.isRequested(["PEEK_DEMO": "true"]))
    }

    func testDemoUsesSystemNotificationsOnlyWhenExplicitlyRequested() {
        XCTAssertFalse(DemoMode.usesSystemNotifications(["PEEK_DEMO": "1"]))
        XCTAssertFalse(DemoMode.usesSystemNotifications(["PEEK_DEMO_NOTIFICATIONS": "1"]))
        XCTAssertTrue(DemoMode.usesSystemNotifications(["PEEK_DEMO": "1", "PEEK_DEMO_NOTIFICATIONS": "1"]))
    }

    func testDemoBriefsNeverSelectCloudEvenWithPreviouslyStoredConsent() {
        let (defaults, name) = TestDefaults.make("demo-briefs")
        defer { TestDefaults.remove(name) }
        defaults.set(MeetingBriefService.EngineChoice.cloud.rawValue, forKey: MeetingBriefService.Keys.engine)
        defaults.set(MeetingBriefService.currentCloudConsentVersion, forKey: MeetingBriefService.Keys.cloudConsentVersion)

        let service = AppEnvironment.makeBriefService(isolatedDefaults: defaults)
        service.setEngine(.cloud, consented: true)

        XCTAssertEqual(service.supportedEngines, [.onDevice])
        XCTAssertEqual(service.engineChoice, .onDevice)
        XCTAssertFalse(service.availability(of: .cloud).isAvailable)
        XCTAssertTrue(service.briefs.isEmpty)
    }

    func testDemoSettingsStartPastOnboardingAndStayApart() throws {
        let (_, name) = TestDefaults.make("demo")
        defer { TestDefaults.remove(name) }
        let defaults = try XCTUnwrap(DemoMode.makeDefaults(suiteName: name))
        XCTAssertTrue(defaults.bool(forKey: "hasCompletedOnboarding"))
        XCTAssertTrue(defaults.bool(forKey: "notificationsEnabled"))
        XCTAssertNotEqual(DemoMode.defaultsSuiteName, Bundle.main.bundleIdentifier)
    }

    // MARK: Scenario

    func testScenarioCoversTheStatesTheMacChecksNeed() throws {
        let events = scenario.events
        let calendars = Set(scenario.calendars.map(\.key))
        XCTAssertTrue(events.allSatisfy { calendars.contains($0.calendarKey) })
        XCTAssertTrue(events.allSatisfy { $0.end > $0.start })

        XCTAssertTrue(events.contains { $0.start < now && $0.end > now && !$0.isAllDay }, "A meeting in progress")
        let renewal = try XCTUnwrap(events.first { $0.key == "renewal" })
        XCTAssertEqual(renewal.start.timeIntervalSince(now), 180, accuracy: 60, "The next meeting starts in about 3 minutes")
        XCTAssertNotNil(renewal.context)
        XCTAssertTrue(events.contains { $0.start.timeIntervalSince(now) > 600 && $0.start.timeIntervalSince(now) <= 900 }, "One in the amber range")
        XCTAssertTrue(events.contains { $0.attendees.contains { $0.isCurrentUser && $0.response == .declined } }, "A declined meeting")
        XCTAssertTrue(events.contains { $0.isAllDay })
        let boardPrep = events.filter { $0.title == "Board prep" }
        XCTAssertEqual(Set(boardPrep.map(\.calendarKey)).count, 2, "A duplicate across calendars")
    }

    func testScenarioUsesOnlyFictionalAddressesAndLinks() {
        let emails = scenario.events.flatMap { $0.attendees.map(\.email) }
            + scenario.events.compactMap(\.context).flatMap { $0.people.map(\.email) }
        XCTAssertFalse(emails.isEmpty)
        for email in emails {
            XCTAssertTrue(email.hasSuffix(".example") || email.hasSuffix("@example.com") || email.hasSuffix("@example.org"), email)
        }
    }

    // MARK: Calendar store

    func testStoreBuildsEventsWithAttendeesAndDistinctIdentities() throws {
        let store = DemoCalendarEventStore(scenario: scenario)
        XCTAssertEqual(store.storedEvents.count, scenario.events.count)
        XCTAssertEqual(Set(store.storedCalendars.map(\.calendarIdentifier)).count, scenario.calendars.count)

        let renewal = try event("renewal", in: store)
        XCTAssertEqual(renewal.attendees?.count, 3)
        XCTAssertEqual(renewal.organizer?.name, "Ada Lovelace")
        XCTAssertEqual(renewal.attendees?.filter(\.isCurrentUser).count, 1)
        XCTAssertEqual(renewal.url?.host, "zoom.us")

        let inputs = MeetingContextProvider.attendeeInputs(for: renewal)
        XCTAssertEqual(inputs.first { $0.isOrganizer }?.email, "ada.lovelace@northwind.example")

        let townHall = try event("town-hall", in: store)
        XCTAssertTrue(townHall.currentUserDeclined)

        let lunch = try event("lunch", in: store)
        XCTAssertNil(lunch.attendees)

        let identities = store.storedEvents.compactMap(\.candidateIdentity)
        XCTAssertEqual(identities.count, store.storedEvents.count)
        XCTAssertEqual(Set(identities.map(\.seriesID)).count, store.storedEvents.count)
        let exportIDs = store.storedEvents.map(CalendarExportEventMapper.stableIdentifier(for:))
        XCTAssertEqual(Set(exportIDs).count, exportIDs.count)
    }

    func testStoreAnswersTheTimeWindowAndCalendars() throws {
        let store = DemoCalendarEventStore(scenario: scenario)
        let work = try XCTUnwrap(store.storedCalendars.first { $0.title == "Demo Work" })
        let window = store.predicateForEvents(withStart: now, end: now.addingTimeInterval(3600), calendars: [work])
        let events = try store.events(matching: window)
        XCTAssertFalse(events.isEmpty)
        XCTAssertTrue(events.allSatisfy { $0.calendar?.calendarIdentifier == work.calendarIdentifier })
        XCTAssertTrue(events.allSatisfy { $0.startDate < now.addingTimeInterval(3600) && $0.endDate > now })
        XCTAssertFalse(events.contains { $0.title == "Morning stand-up" }, "Finished before the window")
        let status = store.authorizationStatus(for: .event)
        if #available(macOS 14.0, *) {
            XCTAssertEqual(status, .fullAccess)
        } else {
            XCTAssertEqual(status, .authorized)
        }
    }

    // MARK: Context file

    func testContextFileMatchesTheDemoEvents() throws {
        let store = DemoCalendarEventStore(scenario: scenario)
        let file = try XCTUnwrap(store.contextFile)
        XCTAssertFalse(file.isStale(now: now))

        let renewal = try event("renewal", in: store)
        let (folderDefaults, folderSuite) = TestDefaults.make("demo-folder")
        defer { TestDefaults.remove(folderSuite) }
        let folder = ContextFolderStore(defaults: folderDefaults, fixedFile: file)
        XCTAssertTrue(folder.hasFolder)
        XCTAssertEqual(folder.status(), .ready(eventCount: 1, generatedAt: file.generatedAt))
        let entry = try XCTUnwrap(folder.entry(
            forEventID: CalendarExportEventMapper.stableIdentifier(for: renewal),
            start: renewal.startDate
        ))
        XCTAssertEqual(entry.bullets.count, 2)
        XCTAssertEqual(entry.links.map(\.url.scheme), ["https"], "The http link is dropped")

        let context = MeetingContextBuilder.make(
            attendees: MeetingContextProvider.attendeeInputs(for: renewal),
            notes: renewal.notes,
            contacts: nil,
            external: entry
        )
        XCTAssertEqual(context.people.first?.role, "CEO")
        XCTAssertEqual(context.people.first?.company, "Northwind")
        XCTAssertTrue(context.headlineIsFromContextFile)
    }

    func testInvitationBoilerplateIsCleanedFromTheInterviewNotes() throws {
        let store = DemoCalendarEventStore(scenario: scenario)
        let interview = try event("interview", in: store)
        let agenda = InvitationTextCleaner.clean(interview.notes) ?? ""
        XCTAssertTrue(agenda.contains("portfolio walkthrough"))
        XCTAssertFalse(agenda.contains("Passcode"))
    }

    // MARK: Calendar manager

    func testCalendarManagerShowsTheDemoCalendarsOnFirstLaunch() throws {
        let (defaults, name) = TestDefaults.make("demo-manager")
        defer { TestDefaults.remove(name) }
        let store = DemoCalendarEventStore(scenario: DemoScenario.make())
        let manager = CalendarManager(eventStore: store, preferencesStore: defaults)
        defer { manager.stopObservingChanges() }
        for calendar in store.storedCalendars {
            XCTAssertTrue(manager.isCalendarEnabled(calendar.calendarIdentifier))
        }
    }

    func testDemoNeverOpensTheCalendarApp() {
        var opened: [URL] = []

        XCTAssertFalse(CalendarAppOpener.open(usesDemoData: true) { opened.append($0) })
        XCTAssertTrue(opened.isEmpty)

        XCTAssertTrue(CalendarAppOpener.open(usesDemoData: false) { opened.append($0) })
        XCTAssertEqual(opened, [CalendarAppOpener.calendarURL])
    }

    func testDemoCalendarIgnoresSavedContactsPreference() {
        let (defaults, name) = TestDefaults.make("demo-contacts")
        defer { TestDefaults.remove(name) }
        defaults.set(true, forKey: MeetingContextProvider.useContactsKey)
        let manager = CalendarManager(
            eventStore: DemoCalendarEventStore(scenario: scenario),
            preferencesStore: defaults,
            usesDemoData: true
        )

        manager.setContactsContext(enabled: true)

        XCTAssertFalse(manager.meetingContextUsesContacts)
    }
}
#endif
