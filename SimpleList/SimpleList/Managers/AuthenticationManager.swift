import Foundation
import AuthenticationServices
import SwiftUI

@MainActor
class AuthenticationManager: NSObject, ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: ASUser?
    @Published var isLoading = false
    
    override init() {
        super.init()
        // Check if user is already signed in
        checkAuthenticationStatus()
    }
    
    func checkAuthenticationStatus() {
        // Check UserDefaults for stored authentication state
        if UserDefaults.standard.bool(forKey: "isAuthenticated") {
            self.isAuthenticated = true
        }
    }
    
    func signInWithApple() {
        print("signInWithApple called")
        isLoading = true
        
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.presentationContextProvider = self
        authorizationController.performRequests()
    }
    
    func signOut() {
        isAuthenticated = false
        currentUser = nil
        UserDefaults.standard.set(false, forKey: "isAuthenticated")
        UserDefaults.standard.removeObject(forKey: "userID")
    }
}

extension AuthenticationManager: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        print("Authorization successful")
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let userID = appleIDCredential.user
            let fullName = appleIDCredential.fullName
            let email = appleIDCredential.email
            
            print("User ID: \(userID)")
            
            // Store user information
            UserDefaults.standard.set(true, forKey: "isAuthenticated")
            UserDefaults.standard.set(userID, forKey: "userID")
            
            // Create user object
            currentUser = ASUser(
                id: userID,
                fullName: fullName,
                email: email
            )
            
            isAuthenticated = true
            print("User authenticated successfully")
        }
        
        isLoading = false
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("Apple Sign In failed: \(error.localizedDescription)")
        isLoading = false
    }
}

extension AuthenticationManager: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        print("Getting presentation anchor")
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            print("Failed to get window")
            return UIWindow()
        }
        print("Found window for presentation")
        return window
    }
}

// Simple user model
struct ASUser {
    let id: String
    let fullName: PersonNameComponents?
    let email: String?
    
    var displayName: String {
        if let fullName = fullName {
            return "\(fullName.givenName ?? "") \(fullName.familyName ?? "")".trimmingCharacters(in: .whitespaces)
        }
        return "User"
    }
} 