import Foundation

struct Subscription: Codable, Identifiable {
    let id: String?
    let userId: String
    let inventoryId: String
    let alertThreshold: Int
    let createdAt: Date?
    let itemName: String?
}
