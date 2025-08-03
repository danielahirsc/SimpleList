import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var authManager: AuthenticationManager
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("SoftCream")
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Profile Icon
                    ZStack {
                        Circle()
                            .fill(Color("LightTeal").opacity(0.2))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Color("DustyBlue"))
                    }
                    
                    // User Info
                    VStack(spacing: 16) {
                        Text("Welcome")
                            .font(.custom("Figtree", size: 24, relativeTo: .title2))
                            .fontWeight(.semibold)
                            .foregroundColor(.black)
                        
                        Text("Manage your account and preferences")
                            .font(.custom("Figtree", size: 16, relativeTo: .body))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                    
                    Spacer()
                    
                    // Sign Out Button
                    Button("Sign Out") {
                        authManager.signOut()
                    }
                    .font(.custom("Figtree", size: 16, relativeTo: .body))
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.red.opacity(0.8))
                    .cornerRadius(12)
                    .padding(.horizontal, 40)
                }
                .padding(.top, 60)
                .padding(.bottom, 40)
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthenticationManager())
} 