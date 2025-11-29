import SwiftUI
import FirebaseAuth

struct InventoryView: View {
    @StateObject private var viewModel = InventoryViewModel()
    @EnvironmentObject var authService: AuthService
    @State private var selectedItem: Inventory?
    
    var body: some View {
        NavigationView {
            ZStack {
                NeoTheme.primaryWhite.ignoresSafeArea()
                
                if viewModel.isLoading && viewModel.items.isEmpty {
                    ProgressView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.items) { item in
                                InventoryItemRow(item: item)
                                    .onTapGesture {
                                        selectedItem = item
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("INVENTORY")
            .sheet(item: $selectedItem) { item in
                SubscriptionSheet(item: item, userId: authService.user?.uid ?? "")
            }
            .task {
                await viewModel.loadInventory()
            }
        }
    }
}

struct InventoryItemRow: View {
    let item: Inventory
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(item.name)
                    .font(.title3.bold())
                Text("Expires in \(item.expiryIn) days")
                    .font(.caption)
            }
            Spacer()
            VStack(alignment: .trailing) {
                if let discount = item.discountedPrice {
                    Text("$\(String(format: "%.2f", discount))")
                        .font(.headline.bold())
                    Text("$\(String(format: "%.2f", item.price))")
                        .strikethrough()
                        .font(.caption)
                        .foregroundColor(.gray)
                } else {
                    Text("$\(String(format: "%.2f", item.price))")
                        .font(.headline.bold())
                }
            }
        }
        .neoCard()
    }
}

struct SubscriptionSheet: View {
    let item: Inventory
    let userId: String
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = InventoryViewModel()
    @State private var threshold = 1
    
    var body: some View {
        VStack(spacing: 30) {
            Text("SUBSCRIBE")
                .font(.title)
                .fontWeight(.black)
                .padding(.top)
            
            Text("Get alerted when \(item.name) expires in:")
                .font(.headline)
            
            HStack(spacing: 20) {
                ForEach(1...3, id: \.self) { days in
                    Button(action: { threshold = days }) {
                        Text("\(days) DAY\(days > 1 ? "S" : "")")
                            .frame(width: 60, height: 60)
                    }
                    .neoButton(color: threshold == days ? NeoTheme.accentYellow : .white)
                }
            }
            
            Button("CONFIRM") {
                Task {
                    await viewModel.subscribe(to: item, threshold: threshold, userId: userId)
                    dismiss()
                }
            }
            .neoButton(color: NeoTheme.accentPink)
            .padding(.top)
        }
        .padding()
        .presentationDetents([.medium])
    }
}

#Preview {
    InventoryView()
        .environmentObject(AuthService.shared)
        .environmentObject(NotificationService())
}
