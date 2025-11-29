import SwiftUI
import FirebaseAuth

struct NotificationsView: View {
    @EnvironmentObject var notificationService: NotificationService
    @EnvironmentObject var authService: AuthService
    
    var body: some View {
        NavigationView {
            ZStack {
                NeoTheme.primaryWhite.ignoresSafeArea()
                
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(notificationService.notifications) { notification in
                            HStack {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(notification.message)
                                        .font(.headline.bold())
                                    Text(notification.createdAt)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                                if !notification.isRead {
                                    Circle()
                                        .fill(NeoTheme.errorRed)
                                        .frame(width: 12, height: 12)
                                        .overlay(Circle().stroke(Color.black, lineWidth: 1))
                                }
                            }
                            .neoCard(color: notification.isRead ? .white : NeoTheme.accentYellow)
                            .foregroundColor(.black)
                            .onTapGesture {
                                if !notification.isRead {
                                    notificationService.markAsRead(notification)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("NOTIFICATIONS")
        }
    }
}

#Preview {
    NotificationsView()
        .environmentObject(AuthService.shared)
        .environmentObject(NotificationService())
}
