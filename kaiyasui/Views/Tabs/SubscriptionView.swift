import SwiftUI
import FirebaseAuth

struct SubscriptionView: View {
    @StateObject private var viewModel = SubscriptionViewModel()
    @EnvironmentObject var authService: AuthService
    
    var body: some View {
        NavigationView {
            ZStack {
                NeoTheme.primaryWhite.ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.subscriptions.isEmpty {
                    Text("NO SUBSCRIPTIONS")
                        .font(.headline)
                        .foregroundColor(.gray)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.subscriptions) { sub in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(sub.itemName ?? "Item ID: \(sub.inventoryId.prefix(5))...")
                                            .font(.headline.bold())
                                            .foregroundColor(.black)
                                        Text("Alert: \(sub.alertThreshold) days before")
                                            .font(.caption)
                                            .foregroundColor(.black)
                                    }
                                    Spacer()
                                }
                                .neoCard(color: NeoTheme.accentBlue)
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("SUBSCRIPTIONS")
            .task {
                if let uid = authService.user?.uid {
                    await viewModel.loadSubscriptions(userId: uid)
                }
            }
        }
    }
}

#Preview {
    SubscriptionView()
        .environmentObject(AuthService.shared)
        .environmentObject(NotificationService())
}
