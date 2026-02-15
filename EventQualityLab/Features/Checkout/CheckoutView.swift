import SwiftUI

// MARK: - CheckoutView

/// Mock checkout screen with a "Pay (Mock)" button.
/// Shows a success state after payment.
struct CheckoutView: View {
    @StateObject private var viewModel: CheckoutViewModel

    init(product: Product) {
        _viewModel = StateObject(wrappedValue: CheckoutViewModel(product: product))
    }

    var body: some View {
        VStack(spacing: 24) {
            if viewModel.paymentSucceeded {
                successView
            } else {
                checkoutForm
            }
        }
        .padding()
        .navigationTitle(viewModel.paymentSucceeded ? "Success" : "Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.trackCheckoutStarted()
        }
    }

    // MARK: - Checkout Form

    private var checkoutForm: some View {
        VStack(spacing: 20) {
            // Order summary card
            VStack(alignment: .leading, spacing: 12) {
                Text("Order Summary")
                    .font(.headline)

                Divider()

                HStack {
                    Text(viewModel.product.name)
                    Spacer()
                    Text(viewModel.product.formattedPrice)
                        .fontWeight(.semibold)
                }

                HStack {
                    Text("Quantity")
                    Spacer()
                    Text("1")
                }

                Divider()

                HStack {
                    Text("Total")
                        .fontWeight(.bold)
                    Spacer()
                    Text(viewModel.product.formattedPrice)
                        .font(.title3.weight(.bold))
                        .foregroundColor(.accentColor)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Payment method indicator
            HStack {
                Image(systemName: "creditcard")
                Text("Payment: Card")
                    .font(.subheadline)
                Spacer()
            }
            .padding()
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()

            // Pay button
            Button {
                viewModel.payMock()
            } label: {
                Text("Pay (Mock)")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .accessibilityIdentifier("pay_button")
        }
    }

    // MARK: - Success View

    private var successView: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)

            Text("Payment Successful!")
                .font(.title.weight(.bold))

            Text("Order ID: \(viewModel.orderId.prefix(8))...")
                .font(.caption)
                .foregroundColor(.secondary)

            Text(viewModel.product.formattedPrice)
                .font(.title2.weight(.semibold))

            Spacer()
        }
        .accessibilityIdentifier("payment_success_view")
    }
}
