import Foundation

// MARK: - Event Specification File

/// Root structure of the analytics event specification contract.
/// Loaded from `events.json` in the app bundle.
struct EventSpecFile: Codable, Sendable {
    let schemaVersion: String
    let events: [String: EventDefinition]

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case events
    }
}

// MARK: - Event Definition

/// Defines the contract for a single analytics event including
/// required/optional properties, types, and allowed values.
struct EventDefinition: Codable, Sendable {
    let required: [String]
    let optional: [String]
    let types: [String: String]
    let allowed: [String: [String]]?
    let description: String?

    init(
        required: [String],
        optional: [String],
        types: [String: String],
        allowed: [String: [String]]? = nil,
        description: String? = nil
    ) {
        self.required = required
        self.optional = optional
        self.types = types
        self.allowed = allowed
        self.description = description
    }
}
