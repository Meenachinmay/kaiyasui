import Foundation

struct Inventory: Codable, Identifiable {
    let id: String
    let name: String
    let price: Double
    let discountedPrice: Double?
    let expiryIn: Int // Days
    // let createdAt: Date? // Optional depending on if backend returns it
    // let updatedAt: Date?
}

// Backend response often: { "id": "...", "name": "...", "price": 10.0, "discounted_price": 5.0, "expiry_in": 2 }
