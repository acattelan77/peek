import Foundation

/// The meeting-context file another app (such as Northwind Notes) writes into a
/// folder the user chose, and Peek only reads (PEEK-213, ADR 0004). It is the
/// reverse direction of the PEEK-111 export: entries are keyed by the export's
/// opaque event `id`, so a writer can match what it read from
/// `Peek --export --json`.
///
/// Version 1 is a maintained contract. Unknown fields are ignored, so writers
/// may add fields; removing or retyping one needs `schemaVersion: 2`.
struct MeetingContextFile: Equatable {
    static let fileName = "peek-context.json"
    static let supportedSchemaVersion = 1

    /// Limits that keep a large or hostile file from slowing the popover.
    enum Limits {
        static let maxFileBytes = 1_048_576
        static let maxEvents = 1000
        static let maxHeadline = 200
        static let maxSummary = 1200
        static let maxBullets = 6
        static let maxBullet = 300
        static let maxPeople = 25
        static let maxPersonField = 200
        static let maxLinks = 6
    }

    /// A file older than this is stale. The meeting page shows its age (PEEK-264).
    static let staleAfter: TimeInterval = 36 * 60 * 60

    struct Person: Equatable {
        let email: String?
        let name: String?
        let role: String?
        let company: String?
        let note: String?
    }

    struct Link: Equatable {
        let title: String
        let url: URL
    }

    struct Entry: Equatable {
        let id: String
        /// Optional occurrence start; recurring events share one `id`.
        let startAt: Date?
        let headline: String?
        let summary: String?
        let bullets: [String]
        let people: [Person]
        let links: [Link]
    }

    enum DecodeError: Error, Equatable {
        case tooLarge
        case malformed
        case unsupportedVersion(Int)
    }

    let generatedAt: Date?
    let entries: [Entry]

    /// Whether `generatedAt` is more than 36 hours before `now`. A file without
    /// `generatedAt` counts as fresh.
    func isStale(now: Date = Date()) -> Bool {
        guard let generatedAt else { return false }
        return now.timeIntervalSince(generatedAt) > Self.staleAfter
    }

    /// The entry for an event occurrence. An entry with `startAt` matches only
    /// that occurrence (within a minute); one without matches every occurrence,
    /// and an exact occurrence match wins over it.
    func entry(forEventID id: String, start: Date?) -> Entry? {
        let candidates = entries.filter { $0.id == id }
        if let start, let exact = candidates.first(where: { entry in
            entry.startAt.map { abs($0.timeIntervalSince(start)) < 60 } ?? false
        }) {
            return exact
        }
        return candidates.first { $0.startAt == nil }
    }

    static func decode(_ data: Data) throws -> MeetingContextFile {
        guard data.count <= Limits.maxFileBytes else { throw DecodeError.tooLarge }
        let raw: Raw
        do {
            raw = try JSONDecoder().decode(Raw.self, from: data)
        } catch {
            throw DecodeError.malformed
        }
        guard raw.schemaVersion == supportedSchemaVersion else {
            throw DecodeError.unsupportedVersion(raw.schemaVersion)
        }
        let entries = (raw.events ?? []).prefix(Limits.maxEvents).compactMap(entry(from:))
        return MeetingContextFile(
            generatedAt: raw.generatedAt.flatMap(parseDate),
            entries: entries
        )
    }

    // MARK: Mapping

    private static func entry(from raw: Raw.Event) -> Entry? {
        guard let id = raw.id, !id.isEmpty else { return nil }
        return Entry(
            id: id,
            startAt: raw.startAt.flatMap(parseDate),
            headline: prose(raw.headline, Limits.maxHeadline),
            summary: prose(raw.summary, Limits.maxSummary),
            bullets: (raw.bullets ?? []).compactMap { prose($0, Limits.maxBullet) }.prefix(Limits.maxBullets).map { $0 },
            people: (raw.people ?? []).prefix(Limits.maxPeople).map {
                Person(
                    email: clipped($0.email, Limits.maxPersonField),
                    name: clipped($0.name, Limits.maxPersonField),
                    role: clipped($0.role, Limits.maxPersonField),
                    company: clipped($0.company, Limits.maxPersonField),
                    note: prose($0.note, Limits.maxSummary)
                )
            },
            links: (raw.links ?? []).compactMap(link(from:)).prefix(Limits.maxLinks).map { $0 }
        )
    }

    /// Only schemes in `ContextLinkPolicy`, so a context file cannot open
    /// local files, scripts or arbitrary apps.
    private static func link(from raw: Raw.Link) -> Link? {
        guard let value = raw.url, let url = URL(string: value), ContextLinkPolicy.isAllowed(url) else { return nil }
        let title = clipped(raw.title, Limits.maxPersonField) ?? url.host ?? value
        return Link(title: title, url: url)
    }

    /// Clipped text shown as a sentence. Writers often copy the value of a
    /// labelled field ("Open with them: report on…"), which starts in lower
    /// case once the label is gone and then reads as if it were cut off.
    private static func prose(_ value: String?, _ limit: Int) -> String? {
        clipped(value, limit).map(sentenceStart)
    }

    /// Upper-cases the first character when it is a lower-case letter, in the
    /// user's locale. Leaves "iPhone", "eBay" and other words whose leading
    /// letters hold another upper-case one unchanged; "block/Square" still
    /// becomes "Block/Square".
    static func sentenceStart(_ value: String) -> String {
        guard let first = value.first, first.isLowercase else { return value }
        let firstWord = value.prefix { $0.isLetter }
        if firstWord.dropFirst().contains(where: \.isUppercase) { return value }
        return String(first).uppercased(with: .current) + value.dropFirst()
    }

    private static func clipped(_ value: String?, _ limit: Int) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
        return trimmed.count > limit ? String(trimmed.prefix(limit - 1)) + "…" : trimmed
    }

    /// ISO 8601 with an offset, with or without fractional seconds, matching
    /// what the PEEK-111 export writes.
    static func parseDate(_ value: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        if let date = formatter.date(from: value) { return date }
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: value)
    }

    private struct Raw: Decodable {
        let schemaVersion: Int
        let generatedAt: String?
        let events: [Event]?

        struct Event: Decodable {
            let id: String?
            let startAt: String?
            let headline: String?
            let summary: String?
            let bullets: [String]?
            let people: [Person]?
            let links: [Link]?
        }

        struct Person: Decodable {
            let email: String?
            let name: String?
            let role: String?
            let company: String?
            let note: String?
        }

        struct Link: Decodable {
            let title: String?
            let url: String?
        }
    }
}

/// The link schemes a context file may use (PEEK-262, ADR 0004). Fixed in code,
/// not configurable: `https` for web pages and `obsidian` for notes. Plain `http`
/// is accepted only for a web app on this Mac: host `localhost` or `127.0.0.1`,
/// no user or password (PEEK-290, ADR 0008). Every other scheme or host (`http`
/// to anywhere else, `file`, `javascript`, `x-apple…`) is dropped when the file
/// is read, and checked again before a click opens a link.
enum ContextLinkPolicy {
    static let allowedSchemes: Set<String> = ["https", "obsidian"]
    static let loopbackHosts: Set<String> = ["localhost", "127.0.0.1"]

    static func isAllowed(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        if scheme == "http" { return isLoopback(url) }
        guard allowedSchemes.contains(scheme) else { return false }
        switch scheme {
        case "https":
            return !(url.host ?? "").isEmpty
        default:
            // "obsidian://open?vault=…": something after the scheme is required.
            return url.absoluteString.count > scheme.count + "://".count
        }
    }

    /// `http://localhost:4242/…` or `http://127.0.0.1/…`, with no credentials.
    private static func isLoopback(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased(), loopbackHosts.contains(host) else { return false }
        return url.user == nil && url.password == nil
    }
}
