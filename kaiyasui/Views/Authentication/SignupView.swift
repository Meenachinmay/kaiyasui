import SwiftUI

struct SignupView: View {
    @EnvironmentObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        VStack(spacing: 20) {
            Text("JOIN US")
                .font(.system(size: 40, weight: .black))
                .padding(.bottom, 20)
            
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(NeoTheme.errorRed)
                    .font(.caption.bold())
            }
            
            TextField("Email", text: $email)
                .neoTextField()
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
            
            SecureField("Password", text: $password)
                .neoTextField()
            
            SecureField("Confirm Password", text: $confirmPassword)
                .neoTextField()
            
            Button(action: signup) {
                if isLoading {
                    ProgressView()
                        .tint(.black)
                } else {
                    Text("CREATE ACCOUNT")
                }
            }
            .neoButton(color: NeoTheme.accentPink)
            .disabled(isLoading)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(NeoTheme.primaryWhite)
    }
    
    private func signup() {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Fields cannot be empty"
            return
        }
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            return
        }
        
        isLoading = true
        errorMessage = nil
        Task {
            do {
                try await authService.signUp(email: email, password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

#Preview {
    SignupView()
        .environmentObject(AuthService.shared)
}
