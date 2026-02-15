import SwiftUI

// MARK: - ProductListViewModel

/// View model for the product listing screen.
/// Loads products from the bundle and tracks the `product_list_viewed` event.
final class ProductListViewModel: ObservableObject {
    @Published var products: [Product] = []
    @Published var hasTrackedView = false

    func loadProducts() {
        guard products.isEmpty else { return }
        do {
            products = try EventSpecLoader.loadProducts()
        } catch {
            print("⚠️ Failed to load products: \(error)")
        }
    }

    func trackListViewed() {
        guard !hasTrackedView else { return }
        hasTrackedView = true
        EventLogger.shared.track(name: "product_list_viewed", payload: [
            "screen": "product_list",
            "timestamp_ms": EventLogger.nowTimestampMs,
            "ab_variant": "A"
        ])
    }
}
