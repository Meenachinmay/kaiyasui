import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingForgotPassword = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("LOGIN")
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
                
                Button(action: login) {
                    if isLoading {
                        ProgressView()
                            .tint(.black)
                    } else {
                        Text("ENTER")
                    }
                }
                .neoButton(color: NeoTheme.accentYellow)
                .disabled(isLoading)
                
                Button("Forgot Password?") {
                    showingForgotPassword = true
                }
                .font(.headline)
                .foregroundColor(.black)
                .padding(.top)
                
                NavigationLink(destination: SignupView()) {
                    Text("CREATE ACCOUNT")
                        .font(.headline.bold())
                        .foregroundColor(.black)
                        .padding()
                        .overlay(
                            Rectangle()
                                .stroke(Color.black, lineWidth: 2)
                        )
                }
                .padding(.top)
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(NeoTheme.primaryWhite)
            .sheet(isPresented: $showingForgotPassword) {
                ForgotPasswordView()
            }
        }
    }
    
    private func login() {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                try await authService.signIn(email: email, password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

struct ForgotPasswordView: View {
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var message: String?
    
    var body: some View {
        VStack(spacing: 20) {
            Text("RESET PASSWORD")
                .font(.title)
                .fontWeight(.black)
            
            TextField("Email", text: $email)
                .neoTextField()
            
            Button("SEND RESET LINK") {
                Task {
                    do {
                        try await AuthService.shared.forgotPassword(email: email)
                        message = "Check your email."
                    } catch {
                        message = error.localizedDescription
                    }
                }
            }
            .neoButton(color: NeoTheme.accentPink)
            
            if let message = message {
                Text(message)
                    .font(.headline)
            }
            
            Spacer()
        }
        .padding()
        .background(NeoTheme.primaryWhite)
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthService.shared)
}
