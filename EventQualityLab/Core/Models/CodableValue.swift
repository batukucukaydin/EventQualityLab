import Foundation

// MARK: - CodableValue

/// A type-erased Codable wrapper for heterogeneous analytics payloads.
/// Supports String, Int, Double, and Bool values.
enum CodableValue: Codable, Sendable, CustomStringConvertible {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)
    case null

    // MARK: Codable

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let v = try? container.decode(Bool.self) { self = .bool(v) }
        else if let v = try? container.decode(Int.self) { self = .int(v) }
        else if let v = try? container.decode(Double.self) { self = .double(v) }
        else if let v = try? container.decode(String.self) { self = .string(v) }
        else { self = .null }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let v): try container.encode(v)
        case .int(let v): try container.encode(v)
        case .double(let v): try container.encode(v)
        case .bool(let v): try container.encode(v)
        case .null: try container.encodeNil()
        }
    }

    // MARK: Factory

    /// Creates a CodableValue from an untyped `Any` value.
    /// Returns `nil` if the value type is unsupported.
    init?(any value: Any) {
        // Bool must come before Int because NSNumber(bool:) matches Int too.
        if let v = value as? Bool { self = .bool(v) }
        else if let v = value as? Int { self = .int(v) }
        else if let v = value as? Double { self = .double(v) }
        else if let v = value as? String { self = .string(v) }
        else { return nil }
    }

    /// Converts back to `Any` for interop.
    var anyValue: Any {
        switch self {
        case .string(let v): return v
        case .int(let v): return v
        case .double(let v): return v
        case .bool(let v): return v
        case .null: return NSNull()
        }
    }

    /// Returns the spec-compatible type name.
    var typeName: String {
        switch self {
        case .string: return "string"
        case .int: return "int"
        case .double: return "double"
        case .bool: return "bool"
        case .null: return "null"
        }
    }

    var description: String {
        switch self {
        case .string(let v): return "\"\(v)\""
        case .int(let v): return "\(v)"
        case .double(let v): return "\(v)"
        case .bool(let v): return "\(v)"
        case .null: return "null"
        }
    }
}
