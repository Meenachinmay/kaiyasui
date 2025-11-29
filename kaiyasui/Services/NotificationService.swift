import Foundation
import SwiftUI
import Combine
import FirebaseFirestore

struct AppNotification: Codable, Identifiable {
    @DocumentID var id: String?
    let userEmail: String
    let itemName: String?
    let message: String
    let status: String
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case userEmail = "user_email"
        case itemName = "item_name"
        case message
        case status
        case createdAt = "created_at"
    }
    
    var isRead: Bool {
        return status != "unread"
    }
}

class NotificationService: ObservableObject {
    @Published var notifications: [AppNotification] = []
    private var db = Firestore.firestore()
    private var listenerRegistration: ListenerRegistration?
    
    var unreadCount: Int {
        notifications.filter { !$0.isRead }.count
    }
    
    func startListening(for email: String) {
        stopListening()
        notifications = [] // Clear previous user data
        guard !email.isEmpty else { return }
        
        // IMPORTANT: Backend writes 'user_email' field. 
        let query = db.collection("notifications")
            .whereField("user_email", isEqualTo: email)
            .whereField("status", isEqualTo: "unread")
        
        listenerRegistration = query.addSnapshotListener { [weak self] snapshot, error in
            if let error = error {
                print("Error listening for notifications: \(error.localizedDescription)")
                return
            }
            
            guard let documents = snapshot?.documents else { return }
            
            self?.notifications = documents.compactMap { doc -> AppNotification? in
                try? doc.data(as: AppNotification.self)
            }
            .sorted { $0.createdAt > $1.createdAt } // Client-side sort if index missing
        }
    }
    
    func stopListening() {
        listenerRegistration?.remove()
    }
    
    func markAsRead(_ notification: AppNotification) {
        guard let id = notification.id else { return }
        db.collection("notifications").document(id).updateData(["status": "read"])
    }
}
