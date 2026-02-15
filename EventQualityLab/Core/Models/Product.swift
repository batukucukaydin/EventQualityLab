import Foundation

// MARK: - Product

/// A product in the mock e-commerce catalog.
struct Product: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let price: Double
    let currency: String
    let category: String

    /// Formatted price string (e.g. "₺2,999.99").
    var formattedPrice: String {
        let symbol: String
        switch currency {
        case "TRY": symbol = "₺"
        case "USD": symbol = "$"
        case "EUR": symbol = "€"
        default: symbol = currency
        }
        return String(format: "%@%.2f", symbol, price)
    }
}
