import Foundation

struct Inventory: Codable, Identifiable {
    let id: String
    let name: String
    let price: Double
    let discountedPrice: Double?
    let expiryIn: Int // Days
}
