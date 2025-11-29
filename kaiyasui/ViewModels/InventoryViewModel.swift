import Foundation
import SwiftUI
import Combine

@MainActor
class InventoryViewModel: ObservableObject {
    @Published var items: [Inventory] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func loadInventory() async {
        isLoading = true
        errorMessage = nil
        do {
            items = try await APIService.shared.fetchInventory()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func subscribe(to item: Inventory, threshold: Int, userId: String) async {
        // logic to subscribe
        isLoading = true
        do {
            try await APIService.shared.createSubscription(userId: userId, inventoryId: item.id, threshold: threshold)
            // Maybe show success toast?
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
