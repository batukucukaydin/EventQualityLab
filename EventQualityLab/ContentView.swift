import SwiftUI

// MARK: - ContentView

/// Root navigation view for the e-commerce flow.
///
/// Navigation flow:
/// `Product List → Product Detail → Checkout → Success`
struct ContentView: View {
    @State private var navigationPath = NavigationPath()
    @State private var checkoutProduct: Product?

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ProductListView()
                .navigationDestination(for: Product.self) { product in
                    ProductDetailView(
                        product: product,
                        navigateToCheckout: $checkoutProduct
                    )
                }
                .navigationDestination(for: CheckoutDestination.self) { dest in
                    CheckoutView(product: dest.product)
                }
        }
        .onChange(of: checkoutProduct) { _ in
            if let product = checkoutProduct {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    navigationPath.append(CheckoutDestination(product: product))
                    checkoutProduct = nil
                }
            }
        }
    }
}

/// Wrapper type for checkout navigation to distinguish from Product navigation.
struct CheckoutDestination: Hashable {
    let product: Product
}
