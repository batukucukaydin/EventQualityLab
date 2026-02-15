import Foundation

// MARK: - AnalyticsSending Protocol

/// Protocol for sending analytics event records to a backend.
protocol AnalyticsSending {
    /// Sends an event record. Implementations should be non-blocking.
    func send(record: EventRecord)
}

// MARK: - MockAnalyticsClient

/// A mock analytics client that writes events to a JSONL file.
///
/// Used for deterministic testing — no real network calls.
/// Events are appended to `sentEvents.jsonl` in the Documents directory.
final class MockAnalyticsClient: AnalyticsSending {
    private let fileURL: URL
    private let encoder = JSONEncoder()

    init(fileName: String = "sentEvents.jsonl") {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.fileURL = docs.appendingPathComponent(fileName)
    }

    func send(record: EventRecord) {
        do {
            let data = try encoder.encode(record)
            guard var line = String(data: data, encoding: .utf8) else { return }
            line += "\n"
            if FileManager.default.fileExists(atPath: fileURL.path) {
                let handle = try FileHandle(forWritingTo: fileURL)
                handle.seekToEndOfFile()
                handle.write(line.data(using: .utf8)!)
                handle.closeFile()
            } else {
                try line.write(to: fileURL, atomically: true, encoding: .utf8)
            }
        } catch {
            print("⚠️ MockAnalyticsClient: Failed to write event — \(error)")
        }
    }
}
