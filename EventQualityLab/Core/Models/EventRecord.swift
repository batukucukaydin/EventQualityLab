import Foundation

// MARK: - EventRecord

/// An immutable record of a tracked analytics event.
/// Stored by `EventRecorder` and exported as JSON for verification.
struct EventRecord: Codable, Sendable {
    /// The event name (e.g. "product_viewed").
    let name: String
    /// The event payload as a dictionary of codable values.
    let payload: [String: CodableValue]
    /// Timestamp in milliseconds since epoch.
    let timestampMs: Int64
    /// Schema version from the spec at the time of recording.
    let schemaVersion: String

    enum CodingKeys: String, CodingKey {
        case name
        case payload
        case timestampMs = "timestamp_ms"
        case schemaVersion = "schema_version"
    }
}
