import SwiftUI
import AuthenticationServices

struct WelcomeView: View {
    @EnvironmentObject private var authManager: AuthenticationManager
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                Spacer()
                
                // App Logo and Title
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(Color("DustyBlue"))
                    
                    Text("SimpleList")
                        .font(.custom("Playfair Display", size: 36, relativeTo: .largeTitle))
                        .fontWeight(.medium)
                        .foregroundColor(Color("DustyBlue"))
                }
                
                // App Description (H3 only)
                VStack(spacing: 16) {
                    Text("Create lists, manage tasks, and stay focused on what matters most.")
                        .font(.custom("Figtree", size: 16, relativeTo: .body))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Sign In Button
                VStack(spacing: 20) {
                    Button(action: {
                        print("Sign in button tapped")
                        authManager.signInWithApple()
                    }) {
                        HStack {
                            Image(systemName: "applelogo")
                                .font(.system(size: 18, weight: .medium))
                            Text("Sign in with Apple")
                                .font(.custom("Figtree", size: 16, relativeTo: .body))
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.black)
                        .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 40)
                    
                    // Test button for development
                    Button(action: {
                        print("Test sign in tapped")
                        authManager.isAuthenticated = true
                        UserDefaults.standard.set(true, forKey: "isAuthenticated")
                    }) {
                        HStack {
                            Image(systemName: "checkmark.circle")
                                .font(.system(size: 18, weight: .medium))
                            Text("Test Sign In (Development)")
                                .font(.custom("Figtree", size: 16, relativeTo: .body))
                                .fontWeight(.medium)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.green)
                        .cornerRadius(8)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.horizontal, 40)
                    
                    if authManager.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Color("LightTeal")))
                            .scaleEffect(1.2)
                    }
                }
                
                Spacer()
                
                // Footer
                Text("Your data stays private and local")
                    .font(.custom("Figtree", size: 14, relativeTo: .caption))
                    .foregroundColor(.gray)
                    .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color("SoftCream"))
        }
        .ignoresSafeArea()
    }
}



#Preview {
    WelcomeView()
        .environmentObject(AuthenticationManager())
} 