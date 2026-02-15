import Foundation

// MARK: - EventSpecError

/// Errors that can occur when loading an event spec.
enum EventSpecError: Error, LocalizedError {
    case fileNotFound(String)
    case decodingFailed(Error)

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let name):
            return "Spec file '\(name).json' not found in bundle."
        case .decodingFailed(let error):
            return "Failed to decode event spec: \(error.localizedDescription)"
        }
    }
}

// MARK: - EventSpecLoader

/// Loads and decodes an event specification from JSON in the app bundle.
final class EventSpecLoader {

    /// Loads the event spec from a JSON file in the given bundle.
    /// - Parameters:
    ///   - fileName: The JSON file name without extension (default: `"events"`).
    ///   - bundle: The bundle to load from (default: `.main`).
    /// - Returns: A decoded `EventSpecFile`.
    static func load(named fileName: String = "events", in bundle: Bundle = .main) throws -> EventSpecFile {
        guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
            throw EventSpecError.fileNotFound(fileName)
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(EventSpecFile.self, from: data)
        } catch let error as DecodingError {
            throw EventSpecError.decodingFailed(error)
        }
    }

    /// Loads products from the bundle.
    static func loadProducts(named fileName: String = "products", in bundle: Bundle = .main) throws -> [Product] {
        guard let url = bundle.url(forResource: fileName, withExtension: "json") else {
            throw EventSpecError.fileNotFound(fileName)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([Product].self, from: data)
    }
}
