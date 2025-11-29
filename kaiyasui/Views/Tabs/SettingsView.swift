import SwiftUI
import FirebaseAuth

struct SettingsView: View {
    @EnvironmentObject var authService: AuthService
    
    var body: some View {
        NavigationView {
            ZStack {
                NeoTheme.primaryWhite.ignoresSafeArea()
                
                VStack(spacing: 30) {
                    VStack(spacing: 10) {
                        Image(systemName: "person.fill")
                            .font(.system(size: 60))
                            .padding()
                            .background(NeoTheme.accentBlue)
                            .clipShape(Circle())
                            .overlay(
                                Circle().stroke(NeoTheme.primaryBlack, lineWidth: 3)
                            )
                        
                        Text(authService.user?.email ?? "No Email")
                            .font(.title2.bold())
                    }
                    .padding(.top, 50)
                    
                    Spacer()
                    
                    Button(action: {
                        try? authService.signOut()
                    }) {
                        Text("LOGOUT")
                    }
                    .neoButton(color: NeoTheme.errorRed)
                    .padding()
                }
            }
            .navigationTitle("SETTINGS")
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthService.shared)
        .environmentObject(NotificationService())
}
