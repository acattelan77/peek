#if DEBUG || PEEK_DEMO
import Foundation

/// The fictional calendars, meetings and context file that demo mode shows
/// (ADR 0007). Every person, company, link and address here is invented; the
/// times are relative to `now`, so each launch shows every state again: a
/// meeting in progress, one about to start, one in the amber range, a lunch
/// block, a declined meeting, a duplicate across calendars, all-day events and
/// days with events across the month. Compiled only into Debug and test
/// installer builds, never into an App Store or Developer ID build.
struct DemoScenario {
    enum Tint: Equatable {
        case work
        case personal
        case holidays
    }

    struct CalendarSpec: Equatable {
        let key: String
        let title: String
        let tint: Tint
    }

    enum Response: Equatable {
        case accepted
        case tentative
        case declined
        case pending
    }

    struct Person: Equatable {
        let name: String
        let email: String
        var isOrganizer = false
        var isCurrentUser = false
        var response: Response = .accepted
    }

    struct ContextPerson: Equatable {
        let email: String
        let role: String?
        let company: String?
        let note: String?
    }

    struct ContextLink: Equatable {
        let title: String
        let url: String
    }

    /// One `events[]` entry of the demo `peek-context.json`.
    struct Context: Equatable {
        let headline: String?
        let summary: String?
        let bullets: [String]
        let people: [ContextPerson]
        let links: [ContextLink]
    }

    struct EventSpec: Equatable {
        let key: String
        let title: String
        let calendarKey: String
        let start: Date
        let end: Date
        var isAllDay = false
        var location: String?
        var url: String?
        var notes: String?
        var attendees: [Person] = []
        var context: Context?
    }

    struct Priority: Equatable {
        let text: String
        let done: Bool
    }

    struct DaySpec: Equatable {
        let date: Date
        let headline: String
        let priorities: [Priority]
        let links: [ContextLink]
    }

    let generatedAt: Date
    /// The time zone `day.date` is a local date in.
    let timeZone: TimeZone
    let calendars: [CalendarSpec]
    let events: [EventSpec]
    let day: DaySpec

    // MARK: The scenario

    static func make(now: Date = Date(), calendar: Calendar = .autoupdatingCurrent) -> DemoScenario {
        let minute = calendar.dateInterval(of: .minute, for: now)?.start ?? now
        let today = calendar.startOfDay(for: now)
        func at(_ minutes: Int) -> Date { minute.addingTimeInterval(TimeInterval(minutes * 60)) }
        func day(_ offset: Int, hour: Int = 0, minute: Int = 0) -> Date {
            let base = calendar.date(byAdding: .day, value: offset, to: today) ?? today
            return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
        }

        let me = Person(name: "You", email: "you@example.com", isCurrentUser: true)
        let ada = Person(name: "Ada Lovelace", email: "ada.lovelace@northwind.example", isOrganizer: true)
        let charles = Person(name: "Charles Babbage", email: "charles.babbage@northwind.example", response: .tentative)
        let grace = Person(name: "Grace Hopper", email: "grace.hopper@example.com", isOrganizer: true)
        let alan = Person(name: "Alan Turing", email: "alan.turing@example.com")
        let katherine = Person(name: "Katherine Johnson", email: "katherine.johnson@example.com", response: .pending)
        let hedy = Person(name: "Hedy Lamarr", email: "hedy.lamarr@example.org")

        let calendars = [
            CalendarSpec(key: "work", title: "Demo Work", tint: .work),
            CalendarSpec(key: "personal", title: "Demo Personal", tint: .personal),
            CalendarSpec(key: "holidays", title: "Demo Holidays", tint: .holidays)
        ]

        let events: [EventSpec] = [
            EventSpec(
                key: "standup", title: "Morning stand-up", calendarKey: "work",
                start: at(-120), end: at(-105),
                url: "https://meet.google.com/abc-defg-hij",
                attendees: [grace, alan, me]
            ),
            EventSpec(
                key: "design-review", title: "Design review", calendarKey: "work",
                start: at(-15), end: at(30),
                url: "https://meet.google.com/abc-defg-hij",
                attendees: [grace, katherine, me]
            ),
            EventSpec(
                key: "renewal", title: "Renewal call with Northwind", calendarKey: "work",
                start: at(3), end: at(33),
                url: "https://zoom.us/j/5550100200",
                notes: "Agenda: renewal scope and the second team's rollout.",
                attendees: [ada, charles, me],
                context: Context(
                    headline: "Renewal call: confirm the scope before Friday",
                    summary: "Northwind renews in two weeks. Ada wants a shorter contract; Charles asked for the usage report.",
                    bullets: [
                        "Bring the usage numbers for the last quarter",
                        "Ask when the second team starts"
                    ],
                    people: [
                        ContextPerson(email: ada.email, role: "CEO", company: "Northwind", note: "Prefers short calls"),
                        ContextPerson(email: charles.email, role: "CFO", company: "Northwind", note: nil)
                    ],
                    links: [
                        ContextLink(title: "Account notes", url: "https://example.com/northwind"),
                        // Not on the allowlist: the meeting page must not show it.
                        ContextLink(title: "Insecure link", url: "http://example.com/insecure")
                    ]
                )
            ),
            EventSpec(
                key: "weekly-sync", title: "Team weekly sync", calendarKey: "work",
                start: at(12), end: at(42),
                url: "https://teams.microsoft.com/l/meetup-join/19%3ameeting_demo%40thread.v2/0",
                attendees: [grace, alan, katherine, me]
            ),
            EventSpec(
                key: "lunch", title: "Lunch", calendarKey: "personal",
                start: at(50), end: at(95)
            ),
            EventSpec(
                key: "interview", title: "Candidate interview", calendarKey: "work",
                start: at(120), end: at(165),
                notes: """
                Agenda: portfolio walkthrough, then questions.

                ──────────
                Join Zoom Meeting
                https://zoom.us/j/5550100300

                Meeting ID: 555 010 0300
                Passcode: 000000
                ──────────
                """,
                attendees: [hedy, me]
            ),
            EventSpec(
                key: "town-hall", title: "Company town hall", calendarKey: "work",
                start: at(180), end: at(240),
                url: "https://meet.google.com/abc-defg-hij",
                attendees: [grace, Person(name: "You", email: me.email, isCurrentUser: true, response: .declined)]
            ),
            // The same meeting on two calendars: one notification, one row.
            EventSpec(key: "board-prep-work", title: "Board prep", calendarKey: "work", start: at(300), end: at(330)),
            EventSpec(key: "board-prep-personal", title: "Board prep", calendarKey: "personal", start: at(300), end: at(330)),
            EventSpec(
                key: "release-week", title: "Release week", calendarKey: "work",
                start: day(0), end: day(1), isAllDay: true
            ),
            EventSpec(
                key: "planning", title: "Quarterly planning", calendarKey: "work",
                start: day(1, hour: 10), end: day(1, hour: 11),
                url: "https://meet.google.com/abc-defg-hij",
                attendees: [grace, alan, me]
            ),
            EventSpec(
                key: "holiday", title: "Demo holiday", calendarKey: "holidays",
                start: day(1), end: day(2), isAllDay: true
            ),
            EventSpec(key: "retro", title: "Retrospective", calendarKey: "work", start: day(-3, hour: 11), end: day(-3, hour: 12)),
            EventSpec(key: "workshop", title: "Customer workshop", calendarKey: "work", start: day(2, hour: 15), end: day(2, hour: 17)),
            EventSpec(key: "dentist", title: "Dentist", calendarKey: "personal", start: day(5, hour: 9, minute: 30), end: day(5, hour: 10, minute: 15)),
            EventSpec(key: "offsite", title: "Offsite planning", calendarKey: "work", start: day(9, hour: 14), end: day(9, hour: 16))
        ]

        let daySpec = DaySpec(
            date: today,
            headline: "Demo day: the renewal call comes first",
            priorities: [
                Priority(text: "Confirm the Northwind renewal scope", done: false),
                Priority(text: "Review the candidate's portfolio", done: false),
                Priority(text: "Send the weekly notes", done: true),
                Priority(text: "Plan the offsite", done: false)
            ],
            links: [
                ContextLink(title: "Plan", url: "https://example.com/plan"),
                ContextLink(title: "Day note", url: "obsidian://open?vault=Demo&file=Today")
            ]
        )

        return DemoScenario(generatedAt: minute, timeZone: calendar.timeZone, calendars: calendars, events: events, day: daySpec)
    }

    // MARK: Context file

    /// The scenario's `peek-context.json` (ADR 0004, schema 1). `exportIDs`
    /// maps each event key to the PEEK-111 export id of the event built for it;
    /// events without an id are left out.
    func contextFileJSON(exportIDs: [String: String]) throws -> Data {
        let stamp = ISO8601DateFormatter()
        stamp.formatOptions = [.withInternetDateTime]
        stamp.timeZone = timeZone
        let dayFormatter = DateFormatter()
        dayFormatter.calendar = Calendar(identifier: .gregorian)
        dayFormatter.locale = Locale(identifier: "en_US_POSIX")
        dayFormatter.timeZone = timeZone
        dayFormatter.dateFormat = "yyyy-MM-dd"

        let entries: [[String: Any]] = events.compactMap { event in
            guard let context = event.context, let id = exportIDs[event.key] else { return nil }
            var entry: [String: Any] = ["id": id, "startAt": stamp.string(from: event.start), "bullets": context.bullets]
            entry["headline"] = context.headline
            entry["summary"] = context.summary
            entry["people"] = context.people.map { person -> [String: Any] in
                var value: [String: Any] = ["email": person.email]
                value["role"] = person.role
                value["company"] = person.company
                value["note"] = person.note
                return value
            }
            entry["links"] = context.links.map { ["title": $0.title, "url": $0.url] }
            return entry
        }
        let file: [String: Any] = [
            "schemaVersion": MeetingContextFile.supportedSchemaVersion,
            "generatedAt": stamp.string(from: generatedAt),
            "events": entries,
            "day": [
                "date": dayFormatter.string(from: day.date),
                "headline": day.headline,
                "priorities": day.priorities.map { ["text": $0.text, "done": $0.done] },
                "links": day.links.map { ["title": $0.title, "url": $0.url] }
            ] as [String: Any]
        ]
        return try JSONSerialization.data(withJSONObject: file, options: [.sortedKeys])
    }
}
#endif
