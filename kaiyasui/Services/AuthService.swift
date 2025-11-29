import Foundation
import SwiftUI
import Combine
import FirebaseAuth

enum AuthError: Error {
    case unknown
    case message(String)
}

class AuthService: ObservableObject {
    @Published var user: FirebaseAuth.User?
    
    static let shared = AuthService()
    
    private init() {
        self.user = Auth.auth().currentUser
        
        Auth.auth().addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                self?.user = user
            }
        }
    }
    
    func signUp(email: String, password: String) async throws {
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            // Sync with backend
            try await APIService.shared.createUserInBackend(email: result.user.email ?? "", id: result.user.uid)
        } catch {
            throw AuthError.message(error.localizedDescription)
        }
    }
    
    func signIn(email: String, password: String) async throws {
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            // Sync with backend (idempotent)
            try await APIService.shared.createUserInBackend(email: result.user.email ?? "", id: result.user.uid)
        } catch {
            throw AuthError.message(error.localizedDescription)
        }
    }
    
    func signOut() throws {
        try Auth.auth().signOut()
    }
    
    func forgotPassword(email: String) async throws {
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
        } catch {
            throw AuthError.message(error.localizedDescription)
        }
    }
    
    func syncUser() async {
        guard let user = self.user, let email = user.email else { return }
        try? await APIService.shared.createUserInBackend(email: email, id: user.uid)
    }
}
