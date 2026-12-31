import XCTest
@testable import Peek

final class EventPipelineTests: XCTestCase {
    private struct TestEvent: EventCandidate, Equatable {
        let id: String
        let candidateStartDate: Date?
        let candidateEndDate: Date?
        let isAllDay: Bool
        let candidateTitle: String?
        let candidateNotes: String?
        let currentUserDeclined: Bool
    }

    func testFiltersEndedEvents() {
        let now = Date(timeIntervalSince1970: 1000)
        let ended = TestEvent(
            id: "ended",
            candidateStartDate: now.addingTimeInterval(-3600),
            candidateEndDate: now.addingTimeInterval(-1),
            isAllDay: false,
            candidateTitle: "Past",
            candidateNotes: nil,
            currentUserDeclined: false
        )
        let upcoming = TestEvent(
            id: "upcoming",
            candidateStartDate: now.addingTimeInterval(60),
            candidateEndDate: now.addingTimeInterval(3600),
            isAllDay: false,
            candidateTitle: "Future",
            candidateNotes: nil,
            currentUserDeclined: false
        )

        let settings = EventFilterSettings(hideAllDayEvents: false, hideDeclinedEvents: false, filterKeywords: "")
        let result = EventPipeline.filterAndSelect(
            events: [ended, upcoming],
            now: now,
            settings: settings,
            maxEvents: 5,
            lateGraceMinutes: 5
        )

        XCTAssertEqual(result.upcomingEvents, [upcoming])
    }

    func testHideAllDayEvents() {
        let now = Date(timeIntervalSince1970: 1000)
        let allDay = TestEvent(
            id: "allDay",
            candidateStartDate: now.addingTimeInterval(60),
            candidateEndDate: now.addingTimeInterval(3600),
            isAllDay: true,
            candidateTitle: "All Day",
            candidateNotes: nil,
            currentUserDeclined: false
        )

        let settings = EventFilterSettings(hideAllDayEvents: true, hideDeclinedEvents: false, filterKeywords: "")
        let result = EventPipeline.filterAndSelect(
            events: [allDay],
            now: now,
            settings: settings,
            maxEvents: 5,
            lateGraceMinutes: 5
        )

        XCTAssertTrue(result.upcomingEvents.isEmpty)
    }

    func testHideDeclinedEvents() {
        let now = Date(timeIntervalSince1970: 1000)
        let declined = TestEvent(
            id: "declined",
            candidateStartDate: now.addingTimeInterval(60),
            candidateEndDate: now.addingTimeInterval(3600),
            isAllDay: false,
            candidateTitle: "Declined",
            candidateNotes: nil,
            currentUserDeclined: true
        )

        let settings = EventFilterSettings(hideAllDayEvents: false, hideDeclinedEvents: true, filterKeywords: "")
        let result = EventPipeline.filterAndSelect(
            events: [declined],
            now: now,
            settings: settings,
            maxEvents: 5,
            lateGraceMinutes: 5
        )

        XCTAssertTrue(result.upcomingEvents.isEmpty)
    }

    func testFilterKeywordsExcludesMatches() {
        let now = Date(timeIntervalSince1970: 1000)
        let keep = TestEvent(
            id: "keep",
            candidateStartDate: now.addingTimeInterval(60),
            candidateEndDate: now.addingTimeInterval(3600),
            isAllDay: false,
            candidateTitle: "Team Sync",
            candidateNotes: nil,
            currentUserDeclined: false
        )
        let titleMatch = TestEvent(
            id: "titleMatch",
            candidateStartDate: now.addingTimeInterval(120),
            candidateEndDate: now.addingTimeInterval(3600),
            isAllDay: false,
            candidateTitle: "Canceled: review",
            candidateNotes: nil,
            currentUserDeclined: false
        )
        let notesMatch = TestEvent(
            id: "notesMatch",
            candidateStartDate: now.addingTimeInterval(180),
            candidateEndDate: now.addingTimeInterval(3600),
            isAllDay: false,
            candidateTitle: "Design",
            candidateNotes: "Optional participants",
            currentUserDeclined: false
        )

        let settings = EventFilterSettings(
            hideAllDayEvents: false,
            hideDeclinedEvents: false,
            filterKeywords: "canceled, optional"
        )
        let result = EventPipeline.filterAndSelect(
            events: [keep, titleMatch, notesMatch],
            now: now,
            settings: settings,
            maxEvents: 10,
            lateGraceMinutes: 5
        )

        XCTAssertEqual(result.upcomingEvents, [keep])
    }

    func testSortingByStartDate() {
        let now = Date(timeIntervalSince1970: 1000)
        let later = TestEvent(
            id: "later",
            candidateStartDate: now.addingTimeInterval(3600),
            candidateEndDate: now.addingTimeInterval(7200),
            isAllDay: false,
            candidateTitle: "Later",
            candidateNotes: nil,
            currentUserDeclined: false
        )
        let sooner = TestEvent(
            id: "sooner",
            candidateStartDate: now.addingTimeInterval(600),
            candidateEndDate: now.addingTimeInterval(1200),
            isAllDay: false,
            candidateTitle: "Sooner",
            candidateNotes: nil,
            currentUserDeclined: false
        )

        let settings = EventFilterSettings(hideAllDayEvents: false, hideDeclinedEvents: false, filterKeywords: "")
        let result = EventPipeline.filterAndSelect(
            events: [later, sooner],
            now: now,
            settings: settings,
            maxEvents: 5,
            lateGraceMinutes: 5
        )

        XCTAssertEqual(result.upcomingEvents, [sooner, later])
    }

    func testLateEventWithinGraceBecomesNextEvent() {
        let now = Date(timeIntervalSince1970: 1000)
        let ongoing = TestEvent(
            id: "ongoing",
            candidateStartDate: now.addingTimeInterval(-120),
            candidateEndDate: now.addingTimeInterval(1800),
            isAllDay: false,
            candidateTitle: "Ongoing",
            candidateNotes: nil,
            currentUserDeclined: false
        )
        let future = TestEvent(
            id: "future",
            candidateStartDate: now.addingTimeInterval(600),
            candidateEndDate: now.addingTimeInterval(1200),
            isAllDay: false,
            candidateTitle: "Future",
            candidateNotes: nil,
            currentUserDeclined: false
        )

        let settings = EventFilterSettings(hideAllDayEvents: false, hideDeclinedEvents: false, filterKeywords: "")
        let result = EventPipeline.filterAndSelect(
            events: [future, ongoing],
            now: now,
            settings: settings,
            maxEvents: 5,
            lateGraceMinutes: 5
        )

        XCTAssertEqual(result.nextEvent, ongoing)
    }

    func testLateEventOutsideGraceIgnored() {
        let now = Date(timeIntervalSince1970: 1000)
        let staleOngoing = TestEvent(
            id: "stale",
            candidateStartDate: now.addingTimeInterval(-600),
            candidateEndDate: now.addingTimeInterval(1800),
            isAllDay: false,
            candidateTitle: "Stale",
            candidateNotes: nil,
            currentUserDeclined: false
        )
        let future = TestEvent(
            id: "future",
            candidateStartDate: now.addingTimeInterval(300),
            candidateEndDate: now.addingTimeInterval(900),
            isAllDay: false,
            candidateTitle: "Future",
            candidateNotes: nil,
            currentUserDeclined: false
        )

        let settings = EventFilterSettings(hideAllDayEvents: false, hideDeclinedEvents: false, filterKeywords: "")
        let result = EventPipeline.filterAndSelect(
            events: [staleOngoing, future],
            now: now,
            settings: settings,
            maxEvents: 5,
            lateGraceMinutes: 5
        )

        XCTAssertEqual(result.nextEvent, future)
        XCTAssertEqual(result.upcomingEvents, [future])
    }

    func testLimitedEventsRespectsMax() {
        let now = Date(timeIntervalSince1970: 1000)
        let first = TestEvent(
            id: "first",
            candidateStartDate: now.addingTimeInterval(60),
            candidateEndDate: now.addingTimeInterval(120),
            isAllDay: false,
            candidateTitle: "First",
            candidateNotes: nil,
            currentUserDeclined: false
        )
        let second = TestEvent(
            id: "second",
            candidateStartDate: now.addingTimeInterval(180),
            candidateEndDate: now.addingTimeInterval(240),
            isAllDay: false,
            candidateTitle: "Second",
            candidateNotes: nil,
            currentUserDeclined: false
        )
        let third = TestEvent(
            id: "third",
            candidateStartDate: now.addingTimeInterval(300),
            candidateEndDate: now.addingTimeInterval(360),
            isAllDay: false,
            candidateTitle: "Third",
            candidateNotes: nil,
            currentUserDeclined: false
        )

        let settings = EventFilterSettings(hideAllDayEvents: false, hideDeclinedEvents: false, filterKeywords: "")
        let result = EventPipeline.filterAndSelect(
            events: [first, second, third],
            now: now,
            settings: settings,
            maxEvents: 2,
            lateGraceMinutes: 5
        )

        XCTAssertEqual(result.limitedEvents, [first, second])
    }

    func testVisibleEventsAppliesFiltersWithoutTimeWindowAndSorts() {
        let base = Date(timeIntervalSince1970: 1_000_000)
        func event(_ id: String, offset: TimeInterval, allDay: Bool = false, title: String = "Meeting", declined: Bool = false) -> TestEvent {
            TestEvent(
                id: id,
                candidateStartDate: base.addingTimeInterval(offset),
                candidateEndDate: base.addingTimeInterval(offset + 1800),
                isAllDay: allDay,
                candidateTitle: title,
                candidateNotes: nil,
                currentUserDeclined: declined
            )
        }
        let past = event("past", offset: -86_400)
        let later = event("later", offset: 7200)
        let allDay = event("allDay", offset: 0, allDay: true)
        let declined = event("declined", offset: 60, declined: true)
        let filtered = event("lunch", offset: 120, title: "Lunch")

        let settings = EventFilterSettings(hideAllDayEvents: true, hideDeclinedEvents: true, filterKeywords: "lunch")
        let result = EventPipeline.visibleEvents([later, allDay, declined, filtered, past], settings: settings)

        XCTAssertEqual(result, [past, later])
    }
}

final class AppDelegateLogicTests: XCTestCase {
    func testUpdateIntervalMatchesUrgencyLevel() {
        XCTAssertEqual(StatusBarRefreshPolicy.interval(for: .critical), 5)
        XCTAssertEqual(StatusBarRefreshPolicy.interval(for: .urgent), 5)
        XCTAssertEqual(StatusBarRefreshPolicy.interval(for: .normal), 60)
    }

    func testClickGeometryFindsActualButtonFrameWithoutUsingWindowFrame() {
        let frame = PopoverAnchorGeometry.eventDerivedButtonFrame(
            buttonFrameInWindow: NSRect(x: 5, y: 2, width: 24, height: 20),
            eventLocationInWindow: NSPoint(x: 17, y: 12),
            mouseLocation: NSPoint(x: 667, y: 1_028)
        )

        XCTAssertEqual(frame, NSRect(x: 655, y: 1_018, width: 24, height: 20))
    }

    func testAnchorWindowCentersOnButtonBottomEdge() {
        let frame = PopoverAnchorGeometry.anchorWindowFrame(
            for: NSRect(x: 655, y: 1_018, width: 24, height: 20)
        )

        XCTAssertEqual(frame, NSRect(x: 666.5, y: 1_018, width: 1, height: 1))
    }
}

final class NotificationManagerSignatureTests: XCTestCase {
    func testNotificationContentSignatureChangesWhenTitleChanges() {
        let startDate = Date(timeIntervalSince1970: 1_000)
        let original = NotificationContentSignature.make(
            eventID: "event-1",
            startDate: startDate,
            title: "Team Sync",
            location: "Room A",
            meetingURLString: nil
        )
        let updated = NotificationContentSignature.make(
            eventID: "event-1",
            startDate: startDate,
            title: "Executive Sync",
            location: "Room A",
            meetingURLString: nil
        )

        XCTAssertNotEqual(original, updated)
    }

    func testNotificationContentSignatureChangesWhenLocationOrMeetingLinkChanges() {
        let startDate = Date(timeIntervalSince1970: 1_000)
        let original = NotificationContentSignature.make(
            eventID: "event-1",
            startDate: startDate,
            title: "Team Sync",
            location: "Room A",
            meetingURLString: "https://meet.google.com/abc-defg-hij"
        )
        let relocated = NotificationContentSignature.make(
            eventID: "event-1",
            startDate: startDate,
            title: "Team Sync",
            location: "Room B",
            meetingURLString: "https://meet.google.com/abc-defg-hij"
        )
        let relinked = NotificationContentSignature.make(
            eventID: "event-1",
            startDate: startDate,
            title: "Team Sync",
            location: "Room A",
            meetingURLString: "https://acme.zoom.us/j/123456789"
        )

        XCTAssertNotEqual(original, relocated)
        XCTAssertNotEqual(original, relinked)
    }
}

final class LaunchAtLoginCoordinatorTests: XCTestCase {
    private final class TestLaunchAtLoginController: LaunchAtLoginControlling {
        var currentValue: Bool
        var errorToThrow: Error?
        var mutatesCurrentValue = true

        init(currentValue: Bool) {
            self.currentValue = currentValue
        }

        func setEnabled(_ enabled: Bool) throws {
            if let errorToThrow {
                throw errorToThrow
            }

            if mutatesCurrentValue {
                currentValue = enabled
            }
        }
    }

    private struct TestError: LocalizedError {
        let message: String

        var errorDescription: String? {
            message
        }
    }

    func testLaunchAtLoginCoordinatorAppliesSuccessfulChanges() {
        let controller = TestLaunchAtLoginController(currentValue: false)

        let result = LaunchAtLoginCoordinator.apply(requestedValue: true, controller: controller)

        XCTAssertEqual(result, LaunchAtLoginUpdateResult(effectiveValue: true, errorMessage: nil))
    }

    func testLaunchAtLoginCoordinatorRollsBackWhenControllerThrows() {
        let controller = TestLaunchAtLoginController(currentValue: false)
        controller.errorToThrow = TestError(message: "Registration failed")

        let result = LaunchAtLoginCoordinator.apply(requestedValue: true, controller: controller)

        XCTAssertEqual(
            result,
            LaunchAtLoginUpdateResult(effectiveValue: false, errorMessage: "Registration failed")
        )
    }

    func testLaunchAtLoginCoordinatorReportsMismatchWhenSystemStateDoesNotChange() {
        let controller = TestLaunchAtLoginController(currentValue: false)
        controller.mutatesCurrentValue = false

        let result = LaunchAtLoginCoordinator.apply(requestedValue: true, controller: controller)

        XCTAssertEqual(result.effectiveValue, false)
        XCTAssertEqual(result.errorMessage, "macOS did not enable Launch at Login for Peek.")
    }

    // MARK: - Agenda timeline (PEEK-292)

    private let agendaNow = Date(timeIntervalSince1970: 1_000_000)

    private func agendaEvent(
        _ id: String,
        startsIn minutes: Double,
        lasting duration: Double = 30,
        isAllDay: Bool = false
    ) -> TestEvent {
        let start = agendaNow.addingTimeInterval(minutes * 60)
        return TestEvent(
            id: id,
            candidateStartDate: start,
            candidateEndDate: start.addingTimeInterval(duration * 60),
            isAllDay: isAllDay,
            candidateTitle: id,
            candidateNotes: nil,
            currentUserDeclined: false
        )
    }

    private func agenda(today: [TestEvent], upcoming: [TestEvent]) -> AgendaTimeline<TestEvent> {
        AgendaTimeline.make(today: today, upcoming: upcoming, now: agendaNow) {
            "\($0.id)|\($0.candidateStartDate?.timeIntervalSince1970 ?? 0)"
        }
    }

    private func openingEvent(_ timeline: AgendaTimeline<TestEvent>) -> String? {
        timeline.entries.first { $0.id == timeline.openingID }?.event.id
    }

    func testAgendaKeepsTheNextMeetingInTimeOrder() {
        let finished = agendaEvent("finished", startsIn: -280)
        let next = agendaEvent("next", startsIn: 48)
        let later = agendaEvent("later", startsIn: 1_488)

        let timeline = agenda(today: [finished, next], upcoming: [next, later])

        XCTAssertEqual(timeline.entries.map(\.event.id), ["finished", "next", "later"])
        XCTAssertEqual(timeline.entries.map(\.isNext), [false, true, false])
        XCTAssertEqual(timeline.entries.map(\.upcomingIndex), [nil, 0, 1])
        XCTAssertEqual(openingEvent(timeline), "finished")
    }

    func testAgendaOpensAtTheSecondMeetingBeforeTheNextOne() {
        let earlier = [-240.0, -180, -120, -60].map { agendaEvent("at\(Int($0))", startsIn: $0) }
        let next = agendaEvent("next", startsIn: 10)

        let timeline = agenda(today: earlier + [next], upcoming: [next])

        XCTAssertEqual(openingEvent(timeline), "at-120")
    }

    func testAgendaKeepsAMeetingInProgressBeforeTheNextOne() {
        let finished = agendaEvent("finished", startsIn: -120)
        let running = agendaEvent("running", startsIn: -20, lasting: 60)
        let next = agendaEvent("next", startsIn: 10)

        let timeline = agenda(today: [running, finished, next], upcoming: [next])

        XCTAssertEqual(timeline.entries.map(\.event.id), ["finished", "running", "next"])
        XCTAssertEqual(openingEvent(timeline), "finished")
    }

    func testAgendaLeavesOutTodaysAllDayEventsAndEventsPastTheLimit() {
        let allDay = agendaEvent("all-day", startsIn: -600, lasting: 1_440, isAllDay: true)
        let next = agendaEvent("next", startsIn: 10)
        let pastTheLimit = agendaEvent("past-the-limit", startsIn: 90)

        let timeline = agenda(today: [allDay, next, pastTheLimit], upcoming: [next])

        XCTAssertEqual(timeline.entries.map(\.event.id), ["next"])
        XCTAssertEqual(openingEvent(timeline), "next")
    }

    func testAgendaKeepsTodaysOccurrenceOfASeriesThatIsAlsoUpcoming() {
        let finished = agendaEvent("daily", startsIn: -60)
        let tomorrow = agendaEvent("daily", startsIn: 1_380)

        let timeline = agenda(today: [finished], upcoming: [tomorrow])

        XCTAssertEqual(timeline.entries.map(\.isNext), [false, true])
        XCTAssertEqual(Set(timeline.entries.map(\.id)).count, 2)
    }

    func testAgendaWithNothingUpcomingOpensAtTheLastTwoMeetings() {
        let earlier = [-180.0, -120, -60].map { agendaEvent("at\(Int($0))", startsIn: $0) }

        XCTAssertEqual(openingEvent(agenda(today: earlier, upcoming: [])), "at-120")
        XCTAssertNil(agenda(today: [], upcoming: []).openingID)
    }
}
