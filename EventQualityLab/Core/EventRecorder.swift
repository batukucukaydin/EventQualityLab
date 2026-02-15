import Foundation

// MARK: - EventRecorder

/// Thread-safe, in-memory analytics event store.
///
/// Uses Swift `actor` for automatic thread safety. Records events
/// emitted by `EventLogger` and supports export for testing/debugging.
actor EventRecorder {
    /// Shared singleton used by the default `EventLogger`.
    static let shared = EventRecorder()

    private var events: [EventRecord] = []

    // MARK: - Recording

    /// Records an event to the in-memory store.
    func record(_ event: EventRecord) {
        events.append(event)
    }

    // MARK: - Querying

    /// Returns all recorded events in order.
    func allEvents() -> [EventRecord] {
        events
    }

    /// Returns events matching the given name.
    func events(named name: String) -> [EventRecord] {
        events.filter { $0.name == name }
    }

    /// Returns the total number of recorded events.
    func count() -> Int {
        events.count
    }

    // MARK: - Lifecycle

    /// Clears all recorded events.
    func reset() {
        events.removeAll()
    }

    // MARK: - Export

    /// Encodes all recorded events as a JSON string.
    func exportJSON() throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(events)
        return String(data: data, encoding: .utf8) ?? "[]"
    }

    /// Writes all recorded events to a JSON file at the given URL.
    func exportToFile(at url: URL) throws {
        let json = try exportJSON()
        try json.write(to: url, atomically: true, encoding: .utf8)
    }

    /// Returns the Documents directory URL for event export.
    static var defaultExportURL: URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("events_export.json")
    }
}
