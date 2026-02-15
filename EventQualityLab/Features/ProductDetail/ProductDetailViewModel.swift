import SwiftUI

// MARK: - ProductDetailViewModel

/// View model for the product detail screen.
/// Tracks `product_viewed` on appear and `add_to_cart` on user action.
final class ProductDetailViewModel: ObservableObject {
    let product: Product
    @Published var hasTrackedView = false
    @Published var addedToCart = false

    init(product: Product) {
        self.product = product
    }

    func trackProductViewed() {
        guard !hasTrackedView else { return }
        hasTrackedView = true
        EventLogger.shared.track(name: "product_viewed", payload: [
            "product_id": product.id,
            "price": product.price,
            "currency": product.currency,
            "timestamp_ms": EventLogger.nowTimestampMs,
            "category": product.category
        ])
    }

    func addToCart() {
        addedToCart = true
        EventLogger.shared.track(name: "add_to_cart", payload: [
            "product_id": product.id,
            "quantity": 1,
            "timestamp_ms": EventLogger.nowTimestampMs
        ])
    }
}
