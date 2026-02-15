import SwiftUI

// MARK: - CheckoutViewModel

/// View model for the checkout screen.
/// Tracks `checkout_started` on appear and `payment_succeeded` on mock payment.
final class CheckoutViewModel: ObservableObject {
    let product: Product
    @Published var paymentSucceeded = false
    @Published var hasTrackedCheckout = false
    @Published var orderId = ""

    init(product: Product) {
        self.product = product
    }

    func trackCheckoutStarted() {
        guard !hasTrackedCheckout else { return }
        hasTrackedCheckout = true
        EventLogger.shared.track(name: "checkout_started", payload: [
            "cart_value": product.price,
            "currency": product.currency,
            "timestamp_ms": EventLogger.nowTimestampMs,
            "items_count": 1
        ])
    }

    func payMock() {
        orderId = UUID().uuidString
        paymentSucceeded = true
        EventLogger.shared.track(name: "payment_succeeded", payload: [
            "order_id": orderId,
            "payment_method": "card",
            "timestamp_ms": EventLogger.nowTimestampMs,
            "cart_value": product.price,
            "currency": product.currency
        ])
    }
}
