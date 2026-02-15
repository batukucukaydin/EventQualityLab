import XCTest
@testable import EventQualityLab

final class EventValidatorTests: XCTestCase {
    var validator: EventValidator!

    override func setUpWithError() throws {
        let spec = try EventSpecLoader.load()
        validator = EventValidator(spec: spec, strictMode: true)
    }

    // MARK: - Valid Payloads

    func testValidProductListViewed() {
        let result = validator.validate(eventName: "product_list_viewed", payload: [
            "screen": "product_list",
            "timestamp_ms": 1700000000000
        ])
        XCTAssertTrue(result.isValid, result.prettyDescription)
    }

    func testValidProductViewed() {
        let result = validator.validate(eventName: "product_viewed", payload: [
            "product_id": "prod_001",
            "price": 29.99,
            "currency": "TRY",
            "timestamp_ms": 1700000000000,
            "category": "Electronics"
        ])
        XCTAssertTrue(result.isValid, result.prettyDescription)
    }

    func testValidAddToCart() {
        let result = validator.validate(eventName: "add_to_cart", payload: [
            "product_id": "prod_001",
            "quantity": 1,
            "timestamp_ms": 1700000000000
        ])
        XCTAssertTrue(result.isValid, result.prettyDescription)
    }

    func testValidCheckoutStarted() {
        let result = validator.validate(eventName: "checkout_started", payload: [
            "cart_value": 99.99,
            "currency": "USD",
            "timestamp_ms": 1700000000000,
            "items_count": 2
        ])
        XCTAssertTrue(result.isValid, result.prettyDescription)
    }

    func testValidPaymentSucceeded() {
        let result = validator.validate(eventName: "payment_succeeded", payload: [
            "order_id": "abc-123",
            "payment_method": "card",
            "timestamp_ms": 1700000000000,
            "cart_value": 99.99,
            "currency": "EUR"
        ])
        XCTAssertTrue(result.isValid, result.prettyDescription)
    }

    // MARK: - Missing Required Field

    func testMissingRequiredFieldFails() {
        let result = validator.validate(eventName: "product_viewed", payload: [
            "product_id": "prod_001",
            // missing: price, currency, timestamp_ms
        ])
        XCTAssertFalse(result.isValid)
        XCTAssertTrue(result.errors.contains(where: { $0.contains("Missing required key 'price'") }))
        XCTAssertTrue(result.errors.contains(where: { $0.contains("Missing required key 'currency'") }))
        XCTAssertTrue(result.errors.contains(where: { $0.contains("Missing required key 'timestamp_ms'") }))
    }

    // MARK: - Wrong Type

    func testWrongTypeFails() {
        let result = validator.validate(eventName: "add_to_cart", payload: [
            "product_id": 123,         // should be string
            "quantity": "one",          // should be int
            "timestamp_ms": 1700000000000
        ])
        XCTAssertFalse(result.isValid)
        XCTAssertTrue(result.errors.contains(where: { $0.contains("Type mismatch for 'product_id'") }))
        XCTAssertTrue(result.errors.contains(where: { $0.contains("Type mismatch for 'quantity'") }))
    }

    // MARK: - Unknown Key (Strict Mode)

    func testUnknownKeyFailsInStrictMode() {
        let result = validator.validate(eventName: "product_list_viewed", payload: [
            "screen": "product_list",
            "timestamp_ms": 1700000000000,
            "unknown_field": "oops"
        ])
        XCTAssertFalse(result.isValid)
        XCTAssertTrue(result.errors.contains(where: { $0.contains("Unknown key 'unknown_field'") }))
    }

    func testUnknownKeyPassesInRelaxedMode() {
        validator.strictMode = false
        let result = validator.validate(eventName: "product_list_viewed", payload: [
            "screen": "product_list",
            "timestamp_ms": 1700000000000,
            "unknown_field": "ok_in_relaxed"
        ])
        XCTAssertTrue(result.isValid, result.prettyDescription)
    }

    // MARK: - Allowed Values

    func testDisallowedCurrencyFails() {
        let result = validator.validate(eventName: "product_viewed", payload: [
            "product_id": "prod_001",
            "price": 29.99,
            "currency": "GBP",  // not in allowed list
            "timestamp_ms": 1700000000000
        ])
        XCTAssertFalse(result.isValid)
        XCTAssertTrue(result.errors.contains(where: { $0.contains("not allowed") }))
    }

    func testDisallowedPaymentMethodFails() {
        let result = validator.validate(eventName: "payment_succeeded", payload: [
            "order_id": "abc-123",
            "payment_method": "bitcoin",  // not in allowed list
            "timestamp_ms": 1700000000000
        ])
        XCTAssertFalse(result.isValid)
        XCTAssertTrue(result.errors.contains(where: { $0.contains("not allowed") }))
    }

    // MARK: - Unknown Event

    func testUnknownEventFails() {
        let result = validator.validate(eventName: "nonexistent_event", payload: [:])
        XCTAssertFalse(result.isValid)
        XCTAssertTrue(result.errors.contains(where: { $0.contains("Unknown event") }))
    }

    // MARK: - Int accepted for Double type

    func testIntAcceptedForDoubleType() {
        let result = validator.validate(eventName: "checkout_started", payload: [
            "cart_value": 100,  // Int instead of Double
            "currency": "TRY",
            "timestamp_ms": 1700000000000
        ])
        XCTAssertTrue(result.isValid, "Int should be accepted for 'double' spec type")
    }
}
