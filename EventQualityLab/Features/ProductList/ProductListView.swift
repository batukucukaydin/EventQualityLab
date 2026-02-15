import SwiftUI

// MARK: - ProductListView

/// Displays a list of products in the mock e-commerce catalog.
/// Fires `product_list_viewed` on first appearance.
struct ProductListView: View {
    @StateObject private var viewModel = ProductListViewModel()
    @State private var showDebugPanel = false

    var body: some View {
        List(viewModel.products) { product in
            NavigationLink(value: product) {
                ProductRowView(product: product)
            }
            .accessibilityIdentifier("product_row_\(product.id)")
        }
        .navigationTitle("Products")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if EventLoggerConfiguration.fromLaunchArguments().isUITesting {
                    Button("🐛") { showDebugPanel = true }
                        .accessibilityIdentifier("debug_button")
                }
            }
        }
        .onAppear {
            viewModel.loadProducts()
            viewModel.trackListViewed()
        }
        .onLongPressGesture(minimumDuration: 1.0) {
            showDebugPanel = true
        }
        .sheet(isPresented: $showDebugPanel) {
            DebugPanelView()
        }
    }
}

// MARK: - ProductRowView

/// A single row in the product list.
struct ProductRowView: View {
    let product: Product

    var body: some View {
        HStack(spacing: 12) {
            // Category icon
            Image(systemName: categoryIcon)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 44, height: 44)
                .background(Color.accentColor.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.headline)
                Text(product.category)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text(product.formattedPrice)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.primary)
        }
        .padding(.vertical, 4)
    }

    private var categoryIcon: String {
        switch product.category {
        case "Electronics": return "headphones"
        case "Sports": return "figure.run"
        case "Home": return "cup.and.saucer"
        case "Accessories": return "backpack"
        default: return "bag"
        }
    }
}
