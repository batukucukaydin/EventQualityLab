import SwiftUI

// MARK: - ProductDetailView

/// Displays product details with an "Add to Cart" action.
/// Fires `product_viewed` on appear and `add_to_cart` on button tap.
struct ProductDetailView: View {
    @StateObject private var viewModel: ProductDetailViewModel
    @Binding var navigateToCheckout: Product?

    init(product: Product, navigateToCheckout: Binding<Product?>) {
        _viewModel = StateObject(wrappedValue: ProductDetailViewModel(product: product))
        _navigateToCheckout = navigateToCheckout
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Product image placeholder
                Image(systemName: "shippingbox")
                    .font(.system(size: 80))
                    .foregroundColor(.accentColor)
                    .frame(maxWidth: .infinity, minHeight: 200)
                    .background(Color.accentColor.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                // Product info
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.product.name)
                        .font(.title.weight(.bold))

                    Text(viewModel.product.category)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text(viewModel.product.formattedPrice)
                        .font(.title2.weight(.semibold))
                        .foregroundColor(.accentColor)
                        .padding(.top, 4)

                    Text("Currency: \(viewModel.product.currency)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer(minLength: 20)

                // Add to Cart button
                Button {
                    viewModel.addToCart()
                    navigateToCheckout = viewModel.product
                } label: {
                    Label("Add to Cart", systemImage: "cart.badge.plus")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .accessibilityIdentifier("add_to_cart_button")
            }
            .padding()
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.trackProductViewed()
        }
    }
}
