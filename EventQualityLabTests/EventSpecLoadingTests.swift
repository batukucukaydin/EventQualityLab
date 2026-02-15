import XCTest
@testable import EventQualityLab

final class EventSpecLoadingTests: XCTestCase {

    func testSpecLoadsFromBundle() throws {
        let spec = try EventSpecLoader.load()
        XCTAssertFalse(spec.events.isEmpty, "Spec should contain at least one event")
    }

    func testSchemaVersionParsed() throws {
        let spec = try EventSpecLoader.load()
        XCTAssertEqual(spec.schemaVersion, "1.0")
    }

    func testAllExpectedEventsExist() throws {
        let spec = try EventSpecLoader.load()
        let expectedEvents = [
            "product_list_viewed",
            "product_viewed",
            "add_to_cart",
            "checkout_started",
            "payment_succeeded"
        ]
        for event in expectedEvents {
            XCTAssertNotNil(spec.events[event], "Missing event '\(event)' in spec")
        }
    }

    func testEventDefinitionFields() throws {
        let spec = try EventSpecLoader.load()
        let def = try XCTUnwrap(spec.events["product_viewed"])

        XCTAssertTrue(def.required.contains("product_id"))
        XCTAssertTrue(def.required.contains("price"))
        XCTAssertTrue(def.required.contains("currency"))
        XCTAssertTrue(def.required.contains("timestamp_ms"))
        XCTAssertTrue(def.optional.contains("category"))
        XCTAssertEqual(def.types["price"], "double")
        XCTAssertEqual(def.allowed?["currency"], ["TRY", "USD", "EUR"])
    }

    func testV2BreakingSpecLoads() throws {
        let spec = try EventSpecLoader.load(named: "events_v2_breaking")
        XCTAssertEqual(spec.schemaVersion, "2.0")

        let paymentDef = try XCTUnwrap(spec.events["payment_succeeded"])
        XCTAssertTrue(paymentDef.required.contains("currency"),
                      "v2 spec should require 'currency' on payment_succeeded")
    }

    func testProductsLoad() throws {
        let products = try EventSpecLoader.loadProducts()
        XCTAssertGreaterThanOrEqual(products.count, 3)
        XCTAssertFalse(products[0].id.isEmpty)
    }
}
