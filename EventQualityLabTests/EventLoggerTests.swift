import XCTest
@testable import EventQualityLab

final class EventLoggerTests: XCTestCase {
    var logger: EventLogger!
    var recorder: EventRecorder!

    override func setUp() async throws {
        recorder = EventRecorder()
        var config = EventLoggerConfiguration()
        config.debugAssertsEnabled = false  // prevent test crashes
        config.strictMode = true
        logger = EventLogger(recorder: recorder, configuration: config)
    }

    override func tearDown() async throws {
        await recorder.reset()
    }

    // MARK: - Valid Tracking

    func testTrackValidEventRecordsIt() async throws {
        logger.track(name: "product_list_viewed", payload: [
            "screen": "product_list",
            "timestamp_ms": 1700000000000
        ])

        // Wait for the async Task to complete
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1s

        let events = await recorder.allEvents()
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events.first?.name, "product_list_viewed")
        XCTAssertEqual(events.first?.schemaVersion, "1.0")
    }

    func testTrackMultipleEvents() async throws {
        logger.track(name: "product_list_viewed", payload: [
            "screen": "product_list",
            "timestamp_ms": 1700000000000
        ])
        logger.track(name: "product_viewed", payload: [
            "product_id": "prod_001",
            "price": 29.99,
            "currency": "TRY",
            "timestamp_ms": 1700000000001
        ])

        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s

        let events = await recorder.allEvents()
        XCTAssertEqual(events.count, 2)
        XCTAssertEqual(events[0].name, "product_list_viewed")
        XCTAssertEqual(events[1].name, "product_viewed")
    }

    // MARK: - Invalid Tracking

    func testTrackInvalidEventDoesNotRecord() async throws {
        logger.track(name: "product_viewed", payload: [
            "product_id": "prod_001"
            // missing required: price, currency, timestamp_ms
        ])

        try await Task.sleep(nanoseconds: 100_000_000)

        let events = await recorder.allEvents()
        XCTAssertEqual(events.count, 0, "Invalid events should not be recorded.")
    }

    func testTrackUnknownEventDoesNotRecord() async throws {
        logger.track(name: "fake_event", payload: ["foo": "bar"])
        try await Task.sleep(nanoseconds: 100_000_000)

        let events = await recorder.allEvents()
        XCTAssertEqual(events.count, 0, "Unknown events should not be recorded.")
    }

    // MARK: - Schema Version

    func testSchemaVersion() {
        XCTAssertEqual(logger.schemaVersion, "1.0")
    }
}
