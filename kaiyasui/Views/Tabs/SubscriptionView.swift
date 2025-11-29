import SwiftUI
import FirebaseAuth

struct SubscriptionView: View {
    @StateObject private var viewModel = SubscriptionViewModel()
    @EnvironmentObject var authService: AuthService
    @State private var selectedSubscription: Subscription?
    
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
                                SubscriptionItemRow(sub: sub)
                                    .onTapGesture {
                                        selectedSubscription = sub
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("SUBSCRIPTIONS")
            .sheet(item: $selectedSubscription) { sub in
                DeleteSubscriptionSheet(subscription: sub) {
                    Task {
                        await viewModel.deleteSubscription(sub)
                    }
                }
            }
            .task {
                if let uid = authService.user?.uid {
                    await viewModel.loadSubscriptions(userId: uid)
                }
            }
        }
    }
}

struct SubscriptionItemRow: View {
    let sub: Subscription
    
    var body: some View {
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

struct DeleteSubscriptionSheet: View {
    let subscription: Subscription
    let onDelete: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 30) {
            Text("UNSUBSCRIBE")
                .font(.title)
                .fontWeight(.black)
                .padding(.top)
            
            Text("Stop receiving alerts for:")
                .font(.headline)
            
            Text(subscription.itemName ?? "Unknown Item")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text("Current Alert: \(subscription.alertThreshold) Days before")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Button("CONFIRM DELETE") {
                onDelete()
                dismiss()
            }
            .neoButton(color: NeoTheme.accentPink)
            .padding(.top)
        }
        .padding()
        .presentationDetents([.medium])
    }
}

#Preview {
    SubscriptionView()
        .environmentObject(AuthService.shared)
        .environmentObject(NotificationService())
}
