#if DEBUG || PEEK_DEMO
import AppKit
@preconcurrency import EventKit
import ObjectiveC

/// Demo mode's calendar (ADR 0007): the fictional `DemoScenario` as in-memory
/// EventKit objects. Nothing is saved to the user's calendars, and the real
/// calendar database is never read. Attendees and identifiers come from the
/// scenario, because EventKit offers no public way to set them on an event.
final class DemoCalendarEventStore: CalendarEventStoring {
    private let internalStore = EKEventStore()
    private(set) var storedCalendars: [EKCalendar] = []
    private(set) var storedEvents: [EKEvent] = []
    /// The scenario's `peek-context.json`, keyed by the events built here.
    private(set) var contextFile: MeetingContextFile?

    var notificationObject: AnyObject { self }

    init(scenario: DemoScenario) {
        var calendarsByKey: [String: EKCalendar] = [:]
        for spec in scenario.calendars {
            let calendar = EKCalendar(for: .event, eventStore: internalStore)
            calendar.title = spec.title
            calendar.cgColor = Self.color(for: spec.tint).cgColor
            calendarsByKey[spec.key] = calendar
            storedCalendars.append(calendar)
        }

        var exportIDs: [String: String] = [:]
        for spec in scenario.events {
            guard let calendar = calendarsByKey[spec.calendarKey] else { continue }
            let event = DemoEvent.make(spec: spec, calendar: calendar, store: internalStore)
            storedEvents.append(event)
            exportIDs[spec.key] = CalendarExportEventMapper.stableIdentifier(for: event)
        }
        contextFile = (try? scenario.contextFileJSON(exportIDs: exportIDs)).flatMap { try? MeetingContextFile.decode($0) }
    }

    /// Fictional calendar colors. Calendar colors are user data, not design
    /// values, so they don't come from the design system.
    private static func color(for tint: DemoScenario.Tint) -> NSColor {
        switch tint {
        case .work: return .systemIndigo
        case .personal: return .systemTeal
        case .holidays: return .systemBrown
        }
    }

    // MARK: CalendarEventStoring

    func authorizationStatus(for entityType: EKEntityType) -> EKAuthorizationStatus {
        if #available(macOS 14.0, *) {
            return .fullAccess
        }
        return .authorized
    }

    func calendars(for entityType: EKEntityType) -> [EKCalendar] {
        entityType == .event ? storedCalendars : []
    }

    @available(macOS 14.0, *)
    func requestFullAccessToEvents(completion: @escaping (Bool, Error?) -> Void) {
        DispatchQueue.main.async { completion(true, nil) }
    }

    func requestAccess(to entityType: EKEntityType, completion: @escaping (Bool, Error?) -> Void) {
        DispatchQueue.main.async { completion(true, nil) }
    }

    func predicateForEvents(withStart startDate: Date, end endDate: Date, calendars: [EKCalendar]?) -> NSPredicate {
        let window = NSPredicate(format: "startDate < %@ AND endDate > %@", endDate as NSDate, startDate as NSDate)
        guard let calendars else { return window }
        let identifiers = calendars.map(\.calendarIdentifier)
        return NSCompoundPredicate(andPredicateWithSubpredicates: [
            window,
            NSPredicate(format: "calendar.calendarIdentifier IN %@", identifiers)
        ])
    }

    func events(matching predicate: NSPredicate) throws -> [EKEvent] {
        storedEvents
            .filter { predicate.evaluate(with: $0) }
            .sorted { $0.startDate < $1.startDate }
    }
}

/// An in-memory event whose attendees, organizer and identifier come from the
/// scenario. Created as a plain `EKEvent`, then given this class: it adds no
/// stored properties, only overrides read-only accessors.
final class DemoEvent: EKEvent {
    private final class Extras: NSObject {
        let identifier: String
        let attendees: [EKParticipant]
        let organizer: EKParticipant?

        init(identifier: String, attendees: [EKParticipant], organizer: EKParticipant?) {
            self.identifier = identifier
            self.attendees = attendees
            self.organizer = organizer
        }
    }

    private static var extrasKey: UInt8 = 0

    private var extras: Extras? {
        objc_getAssociatedObject(self, &Self.extrasKey) as? Extras
    }

    override var calendarItemIdentifier: String {
        extras?.identifier ?? super.calendarItemIdentifier
    }

    override var attendees: [EKParticipant]? {
        guard let attendees = extras?.attendees, !attendees.isEmpty else { return nil }
        return attendees
    }

    override var hasAttendees: Bool {
        !(extras?.attendees.isEmpty ?? true)
    }

    override var organizer: EKParticipant? {
        extras?.organizer
    }

    static func make(spec: DemoScenario.EventSpec, calendar: EKCalendar, store: EKEventStore) -> EKEvent {
        let event = EKEvent(eventStore: store)
        event.title = spec.title
        event.startDate = spec.start
        event.endDate = spec.end
        event.isAllDay = spec.isAllDay
        event.calendar = calendar
        event.location = spec.location
        event.notes = spec.notes
        event.url = spec.url.flatMap(URL.init(string:))

        let attendees = spec.attendees.compactMap(DemoParticipant.make(person:))
        let extras = Extras(
            identifier: "demo-\(spec.key)",
            attendees: attendees,
            organizer: attendees.first { $0.isOrganizerInScenario }
        )
        object_setClass(event, DemoEvent.self)
        objc_setAssociatedObject(event, &extrasKey, extras, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return event
    }
}

/// A fictional attendee. EventKit has no public initializer for participants
/// and its own `init` needs private class methods, so the object is allocated
/// without `init`; it adds no stored properties and overrides every accessor
/// the app reads, taking the values from an associated scenario person.
final class DemoParticipant: EKParticipant {
    private final class Box: NSObject {
        let person: DemoScenario.Person

        init(_ person: DemoScenario.Person) {
            self.person = person
        }
    }

    private static var personKey: UInt8 = 0

    static func make(person: DemoScenario.Person) -> DemoParticipant? {
        let allocated = (DemoParticipant.self as AnyObject)
            .perform(NSSelectorFromString("alloc"))?
            .takeRetainedValue()
        guard let participant = allocated as? DemoParticipant else { return nil }
        objc_setAssociatedObject(participant, &personKey, Box(person), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return participant
    }

    private var person: DemoScenario.Person? {
        (objc_getAssociatedObject(self, &Self.personKey) as? Box)?.person
    }

    var isOrganizerInScenario: Bool { person?.isOrganizer ?? false }

    override var name: String? { person?.name }

    override var url: URL {
        URL(string: "mailto:\(person?.email ?? "demo@example.com")") ?? URL(string: "mailto:demo@example.com")!
    }

    override var isCurrentUser: Bool { person?.isCurrentUser ?? false }

    override var participantType: EKParticipantType { .person }

    override var participantRole: EKParticipantRole {
        (person?.isOrganizer ?? false) ? .chair : .required
    }

    override var participantStatus: EKParticipantStatus {
        switch person?.response ?? .pending {
        case .accepted: return .accepted
        case .tentative: return .tentative
        case .declined: return .declined
        case .pending: return .pending
        }
    }

    override var description: String { "DemoParticipant(\(person?.name ?? "?"))" }

    override func isEqual(_ object: Any?) -> Bool { self === (object as AnyObject?) }

    override var hash: Int { ObjectIdentifier(self).hashValue }
}
#endif
