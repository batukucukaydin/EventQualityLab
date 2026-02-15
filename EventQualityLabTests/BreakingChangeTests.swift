import XCTest
@testable import EventQualityLab

/// Demonstrates how a breaking spec change causes existing payloads to fail validation.
///
/// When `events_v2_breaking.json` makes "currency" required on `payment_succeeded`,
/// the old payload (which had "currency" as optional) will fail.
/// This test is **always enabled** and keeps CI green by asserting the failure.
final class BreakingChangeTests: XCTestCase {

    func testV2SpecBreaksOldPaymentPayload() throws {
        // Load the v2 breaking spec
        let spec = try EventSpecLoader.load(named: "events_v2_breaking")
        let validator = EventValidator(spec: spec, strictMode: true)

        // Old payload that WAS valid under v1 (currency is optional)
        let oldPayload: [String: Any] = [
            "order_id": "abc-123",
            "payment_method": "card",
            "timestamp_ms": 1700000000000
            // NOTE: no "currency" key — was optional in v1, required in v2
        ]

        let result = validator.validate(eventName: "payment_succeeded", payload: oldPayload)

        // Under v2, this should FAIL because 'currency' is now required
        XCTAssertFalse(result.isValid, "Old payload should fail under v2 spec")
        XCTAssertTrue(
            result.errors.contains(where: { $0.contains("Missing required key 'currency'") }),
            "Error should mention missing 'currency'. Errors: \(result.errors)"
        )
    }

    func testV2SpecPassesWithUpdatedPayload() throws {
        let spec = try EventSpecLoader.load(named: "events_v2_breaking")
        let validator = EventValidator(spec: spec, strictMode: true)

        // Updated payload that satisfies v2 requirements
        let updatedPayload: [String: Any] = [
            "order_id": "abc-123",
            "payment_method": "card",
            "currency": "TRY",          // now included as required
            "timestamp_ms": 1700000000000
        ]

        let result = validator.validate(eventName: "payment_succeeded", payload: updatedPayload)
        XCTAssertTrue(result.isValid, result.prettyDescription)
    }

    func testV2SchemaVersionIs2() throws {
        let spec = try EventSpecLoader.load(named: "events_v2_breaking")
        XCTAssertEqual(spec.schemaVersion, "2.0")
    }
}
