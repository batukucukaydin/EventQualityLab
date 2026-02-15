import Foundation

// MARK: - ValidationResult

/// The result of validating an analytics event against the spec.
struct ValidationResult: Sendable {
    let isValid: Bool
    let errors: [String]

    /// Human-readable summary of validation result.
    var prettyDescription: String {
        if isValid { return "✅ Valid" }
        return "❌ Validation failed:\n" + errors.map { "  • \($0)" }.joined(separator: "\n")
    }

    static let valid = ValidationResult(isValid: true, errors: [])
}

// MARK: - EventValidator

/// Validates analytics event payloads against the event specification.
///
/// Checks performed:
/// 1. Event name exists in spec
/// 2. All required keys are present
/// 3. No unknown keys (strict mode)
/// 4. Type checking for each value
/// 5. Allowed values enforcement
final class EventValidator {
    let spec: EventSpecFile
    var strictMode: Bool

    init(spec: EventSpecFile, strictMode: Bool = true) {
        self.spec = spec
        self.strictMode = strictMode
    }

    /// Validates an event payload against the specification.
    /// - Parameters:
    ///   - eventName: The event name to validate.
    ///   - payload: The event payload dictionary.
    /// - Returns: A `ValidationResult` with any errors found.
    func validate(eventName: String, payload: [String: Any]) -> ValidationResult {
        var errors: [String] = []

        // 1. Event must exist in spec
        guard let definition = spec.events[eventName] else {
            return ValidationResult(
                isValid: false,
                errors: ["Unknown event '\(eventName)'. Not found in spec (v\(spec.schemaVersion))."]
            )
        }

        // 2. All required keys must be present
        for key in definition.required {
            if payload[key] == nil {
                errors.append("Missing required key '\(key)' for event '\(eventName)'.")
            }
        }

        // 3. No unknown keys in strict mode
        if strictMode {
            let allKnownKeys = Set(definition.required + definition.optional)
            for key in payload.keys {
                if !allKnownKeys.contains(key) {
                    errors.append("Unknown key '\(key)' in event '\(eventName)' (strict mode ON).")
                }
            }
        }

        // 4. Type checking
        for (key, value) in payload {
            if let expectedType = definition.types[key] {
                if !typeMatches(value: value, expectedType: expectedType) {
                    let actualType = describeType(of: value)
                    errors.append("Type mismatch for '\(key)': expected '\(expectedType)', got '\(actualType)'.")
                }
            }
        }

        // 5. Allowed values enforcement
        if let allowedMap = definition.allowed {
            for (key, allowedValues) in allowedMap {
                if let value = payload[key] as? String {
                    if !allowedValues.contains(value) {
                        errors.append(
                            "Value '\(value)' not allowed for '\(key)'. Allowed: \(allowedValues)."
                        )
                    }
                }
            }
        }

        return ValidationResult(isValid: errors.isEmpty, errors: errors)
    }

    // MARK: - Private Helpers

    private func typeMatches(value: Any, expectedType: String) -> Bool {
        switch expectedType {
        case "string": return value is String
        case "int":    return value is Int
        case "double": return value is Double || value is Int
        case "bool":   return value is Bool
        default:       return false
        }
    }

    private func describeType(of value: Any) -> String {
        if value is String { return "string" }
        if value is Bool { return "bool" }
        if value is Int { return "int" }
        if value is Double { return "double" }
        return String(describing: type(of: value))
    }
}
