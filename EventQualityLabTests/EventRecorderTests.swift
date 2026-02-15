import XCTest
@testable import EventQualityLab

final class EventRecorderTests: XCTestCase {
    var recorder: EventRecorder!

    override func setUp() async throws {
        recorder = EventRecorder()
    }

    // MARK: - Record & Retrieve

    func testRecordAndRetrieveEvents() async {
        let event = makeRecord(name: "test_event")
        await recorder.record(event)

        let all = await recorder.allEvents()
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.name, "test_event")
    }

    func testEventsNamedFilter() async {
        await recorder.record(makeRecord(name: "event_a"))
        await recorder.record(makeRecord(name: "event_b"))
        await recorder.record(makeRecord(name: "event_a"))

        let filtered = await recorder.events(named: "event_a")
        XCTAssertEqual(filtered.count, 2)
    }

    func testCount() async {
        await recorder.record(makeRecord(name: "a"))
        await recorder.record(makeRecord(name: "b"))
        let count = await recorder.count()
        XCTAssertEqual(count, 2)
    }

    // MARK: - Reset

    func testReset() async {
        await recorder.record(makeRecord(name: "a"))
        await recorder.record(makeRecord(name: "b"))

        await recorder.reset()

        let all = await recorder.allEvents()
        XCTAssertTrue(all.isEmpty, "Reset should clear all events")
    }

    // MARK: - Export

    func testExportJSON() async throws {
        await recorder.record(makeRecord(name: "export_test"))

        let json = try await recorder.exportJSON()
        XCTAssertTrue(json.contains("export_test"))
        XCTAssertTrue(json.contains("schema_version"))
    }

    func testExportToFile() async throws {
        await recorder.record(makeRecord(name: "file_export_test"))

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_export.json")
        try await recorder.exportToFile(at: url)

        let data = try Data(contentsOf: url)
        let decoded = try JSONDecoder().decode([EventRecord].self, from: data)
        XCTAssertEqual(decoded.count, 1)
        XCTAssertEqual(decoded.first?.name, "file_export_test")

        // Cleanup
        try? FileManager.default.removeItem(at: url)
    }

    // MARK: - Helpers

    private func makeRecord(name: String) -> EventRecord {
        EventRecord(
            name: name,
            payload: ["key": .string("value")],
            timestampMs: Int64(Date().timeIntervalSince1970 * 1000),
            schemaVersion: "1.0"
        )
    }
}
