import XCTest

/// Full e-commerce flow UI test that verifies correct analytics events are emitted.
///
/// Steps:
/// 1. Launch app with `-ui_testing -reset_events_on_launch`
/// 2. Product list appears → `product_list_viewed`
/// 3. Tap first product → `product_viewed`
/// 4. Tap "Add to Cart" → `add_to_cart`
/// 5. Checkout screen appears → `checkout_started`
/// 6. Tap "Pay (Mock)" → `payment_succeeded`
/// 7. Export events via debug panel
/// 8. Read clipboard JSON and assert event names in order
final class EventQualityLabUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-ui_testing", "-reset_events_on_launch"]
    }

    func testFullCheckoutFlowEmitsCorrectEvents() throws {
        app.launch()

        // 1. Product list is visible
        let firstProduct = app.cells.matching(identifier: "product_row_prod_001").firstMatch
        XCTAssertTrue(firstProduct.waitForExistence(timeout: 5), "Product list should show products")

        // 2. Tap first product → navigates to detail
        firstProduct.tap()

        // 3. Tap "Add to Cart" → navigates to checkout
        let addToCartButton = app.buttons["add_to_cart_button"]
        XCTAssertTrue(addToCartButton.waitForExistence(timeout: 3), "Add to Cart button should exist")
        addToCartButton.tap()

        // 4. Wait for checkout screen, then tap "Pay (Mock)"
        let payButton = app.buttons["pay_button"]
        XCTAssertTrue(payButton.waitForExistence(timeout: 5), "Pay button should exist on checkout")
        payButton.tap()

        // 5. Verify success state
        let successView = app.otherElements["payment_success_view"]
        XCTAssertTrue(successView.waitForExistence(timeout: 3), "Payment success view should appear")

        // 6. Open debug panel and export events
        let debugButton = app.buttons["debug_button"]
        XCTAssertTrue(debugButton.waitForExistence(timeout: 3), "Debug button should exist in UI testing mode")
        // Need to go back to ProductList first for the debug button
        // Navigate back by tapping the back button twice (Checkout -> Detail -> List)
        // Actually the debug button is in the toolbar of ProductListView
        // Let me navigate back
        app.navigationBars.buttons.element(boundBy: 0).tap()
        sleep(1)

        // Now we might be at the detail or list view; try to go further back if needed
        if app.navigationBars.buttons.count > 0 {
            let backButton = app.navigationBars.buttons.element(boundBy: 0)
            if backButton.exists && backButton.label != "Products" {
                backButton.tap()
                sleep(1)
            }
        }

        // Now tap the debug button
        XCTAssertTrue(debugButton.waitForExistence(timeout: 3), "Debug button should be visible")
        debugButton.tap()

        // 7. Tap "Export Recorded Events"
        let exportButton = app.buttons["export_events_button"]
        XCTAssertTrue(exportButton.waitForExistence(timeout: 3), "Export button should exist")
        exportButton.tap()

        // 8. Wait for export to complete
        let exportedText = app.staticTexts["export_path_label"]
        XCTAssertTrue(exportedText.waitForExistence(timeout: 5), "Export path should appear after export")

        // 9. Read from clipboard and verify events
        sleep(1)
        guard let clipboardJSON = UIPasteboard.general.string,
              let data = clipboardJSON.data(using: .utf8) else {
            XCTFail("Clipboard should contain exported events JSON")
            return
        }

        struct MinimalEvent: Decodable {
            let name: String
        }

        let events = try JSONDecoder().decode([MinimalEvent].self, from: data)
        let eventNames = events.map(\.name)

        let expectedSequence = [
            "product_list_viewed",
            "product_viewed",
            "add_to_cart",
            "checkout_started",
            "payment_succeeded"
        ]

        // Verify all expected events are present in order
        XCTAssertGreaterThanOrEqual(eventNames.count, expectedSequence.count,
            "Should have at least \(expectedSequence.count) events, got \(eventNames.count): \(eventNames)")

        var searchIndex = 0
        for expected in expectedSequence {
            guard let foundIndex = eventNames[searchIndex...].firstIndex(of: expected) else {
                XCTFail("Expected event '\(expected)' not found after index \(searchIndex). Events: \(eventNames)")
                return
            }
            searchIndex = foundIndex + 1
        }
    }
}
