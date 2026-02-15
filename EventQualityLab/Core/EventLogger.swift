import Foundation

// MARK: - EventLogger

/// The main analytics SDK entry point.
///
/// Validates event payloads against the spec, records them via `EventRecorder`,
/// and optionally forwards to an `AnalyticsSending` client.
///
/// - In **DEBUG** (with `debugAssertsEnabled`): invalid events trigger `assertionFailure`.
/// - In **RELEASE**: invalid events are logged and dropped.
final class EventLogger {
    /// Shared singleton for app-wide analytics tracking.
    static let shared = EventLogger()

    private(set) var configuration: EventLoggerConfiguration
    private var validator: EventValidator
    let recorder: EventRecorder
    var analyticsClient: AnalyticsSending?

    // MARK: - Init

    init(
        spec: EventSpecFile? = nil,
        recorder: EventRecorder? = nil,
        configuration: EventLoggerConfiguration = .init()
    ) {
        self.configuration = configuration
        self.recorder = recorder ?? .shared

        let loadedSpec: EventSpecFile
        if let spec = spec {
            loadedSpec = spec
        } else {
            loadedSpec = (try? EventSpecLoader.load()) ?? EventSpecFile(schemaVersion: "0.0", events: [:])
        }
        self.validator = EventValidator(spec: loadedSpec, strictMode: configuration.strictMode)
    }

    // MARK: - Configuration

    /// Reconfigures the logger. Call from `App.init` after reading launch args.
    func configure(_ newConfig: EventLoggerConfiguration) {
        self.configuration = newConfig
        self.validator.strictMode = newConfig.strictMode
    }

    /// Reloads the event spec from a new spec file.
    func reloadSpec(_ spec: EventSpecFile) {
        self.validator = EventValidator(spec: spec, strictMode: configuration.strictMode)
    }

    // MARK: - Tracking

    /// Tracks an analytics event.
    ///
    /// 1. Validates the payload against the spec.
    /// 2. In DEBUG with assertions enabled: crashes on invalid payloads.
    /// 3. Records the event via `EventRecorder`.
    /// 4. Optionally sends via `AnalyticsSending` client.
    ///
    /// - Parameters:
    ///   - name: The event name (must exist in spec).
    ///   - payload: The event payload dictionary.
    func track(name: String, payload: [String: Any]) {
        let result = validator.validate(eventName: name, payload: payload)

        if !result.isValid {
            #if DEBUG
            if configuration.debugAssertsEnabled {
                assertionFailure("EventLogger: \(result.prettyDescription)")
            }
            #endif
            print("⚠️ EventLogger: \(result.prettyDescription)")
            return
        }

        let codablePayload = payload.compactMapValues { CodableValue(any: $0) }
        let timestampMs: Int64
        if let ts = payload["timestamp_ms"] as? Int {
            timestampMs = Int64(ts)
        } else {
            timestampMs = Int64(Date().timeIntervalSince1970 * 1000)
        }

        let record = EventRecord(
            name: name,
            payload: codablePayload,
            timestampMs: timestampMs,
            schemaVersion: validator.spec.schemaVersion
        )

        Task {
            await recorder.record(record)
            analyticsClient?.send(record: record)
        }
    }

    /// The current schema version from the loaded spec.
    var schemaVersion: String {
        validator.spec.schemaVersion
    }
}

// MARK: - Convenience

extension EventLogger {
    /// Returns a timestamp in milliseconds for use in payloads.
    static var nowTimestampMs: Int {
        Int(Date().timeIntervalSince1970 * 1000)
    }
}
