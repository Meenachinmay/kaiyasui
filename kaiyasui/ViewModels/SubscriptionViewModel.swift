import Foundation
import SwiftUI
import Combine

@MainActor
class SubscriptionViewModel: ObservableObject {
    @Published var subscriptions: [Subscription] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func loadSubscriptions(userId: String) async {
        isLoading = true
        errorMessage = nil
        do {
            subscriptions = try await APIService.shared.fetchSubscriptions(for: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func deleteSubscription(_ subscription: Subscription) async {
        guard let subId = subscription.id else { return }
        
        isLoading = true
        errorMessage = nil
        do {
            try await APIService.shared.deleteSubscription(id: subId)
            if let index = subscriptions.firstIndex(where: { $0.id == subId }) {
                subscriptions.remove(at: index)
            }
        } catch {
            errorMessage = "Failed to delete: \(error.localizedDescription)"
        }
        isLoading = false
    }
}
