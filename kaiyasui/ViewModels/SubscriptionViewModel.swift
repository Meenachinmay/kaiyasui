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
}
