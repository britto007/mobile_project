import Foundation
import SwiftUI
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

// MARK: - Lab 2 (Class Reference Type) + States (ObservableObject / @Published) + Lab 4 (Firebase Auth)
final class AuthViewModel: ObservableObject {
    @Published var userId: String? = nil
    @Published var userName: String = ""
    @Published var userEmail: String = ""
    @Published var userRole: UserRole = .user
    @Published var isSignedIn: Bool = false
    @Published var isDemoMode: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private var authStateHandle: AuthStateDidChangeListenerHandle?

    var isFirebaseConfigured: Bool {
        FirebaseApp.app() != nil
    }

    init() {
        guard FirebaseApp.app() != nil else { return }

        // Keep session synchronized automatically with Firebase Authentication
        authStateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            if let user = user {
                self.loadUserProfile(uid: user.uid, fallbackEmail: user.email ?? "")
            } else if !self.isDemoMode {
                DispatchQueue.main.async {
                    self.userId = nil
                    self.userName = ""
                    self.userEmail = ""
                    self.userRole = .user
                    self.isSignedIn = false
                }
            }
        }
    }

    deinit {
        if let handle = authStateHandle, FirebaseApp.app() != nil {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    // MARK: - Lab 4: Firebase Email/Password Sign Up + Save Role to Firestore
    func signUp(name: String, email: String, password: String, role: UserRole) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        // Lab 1: Guard Statements for Early Input Validation
        guard !trimmedName.isEmpty else {
            errorMessage = "Please enter your full name."
            return
        }
        guard trimmedEmail.contains("@"), trimmedEmail.contains(".") else {
            errorMessage = "Please enter a valid email address."
            return
        }
        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters."
            return
        }
        guard isFirebaseConfigured else {
            errorMessage = "GoogleService-Info.plist is missing. Add it from Firebase Console or use Demo Mode below."
            return
        }

        isLoading = true
        errorMessage = nil

        Auth.auth().createUser(withEmail: trimmedEmail, password: password) { [weak self] result, error in
            guard let self = self else { return }

            if let error = error {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.errorMessage = error.localizedDescription
                }
                return
            }

            guard let uid = result?.user.uid else {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.errorMessage = "Could not retrieve new user ID."
                }
                return
            }

            let profile = UserProfile(
                id: uid,
                name: trimmedName,
                email: trimmedEmail,
                role: role,
                createdAt: Date()
            )

            // Save user's role (Admin or Passenger) to Firestore `users/{uid}`
            do {
                try Firestore.firestore()
                    .collection("users")
                    .document(uid)
                    .setData(from: profile)
            } catch {
                print("Warning: Could not save user profile: \(error.localizedDescription)")
            }

            DispatchQueue.main.async {
                self.isDemoMode = false
                self.userId = uid
                self.userName = trimmedName
                self.userEmail = trimmedEmail
                self.userRole = role
                self.isSignedIn = true
                self.isLoading = false
            }
        }
    }

    // MARK: - Lab 4: Firebase Email/Password Sign In
    func signIn(email: String, password: String) {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !trimmedEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both email and password."
            return
        }
        guard isFirebaseConfigured else {
            errorMessage = "GoogleService-Info.plist is missing. Add it from Firebase Console or use Demo Mode below."
            return
        }

        isLoading = true
        errorMessage = nil

        Auth.auth().signIn(withEmail: trimmedEmail, password: password) { [weak self] result, error in
            guard let self = self else { return }

            if let error = error {
                DispatchQueue.main.async {
                    self.isLoading = false
                    self.errorMessage = error.localizedDescription
                }
                return
            }

            guard let user = result?.user else {
                DispatchQueue.main.async {
                    self.isLoading = false
                }
                return
            }

            self.loadUserProfile(uid: user.uid, fallbackEmail: user.email ?? trimmedEmail)
        }
    }

    // MARK: - Fetch Role Profile from Firestore `users/{uid}`
    private func loadUserProfile(uid: String, fallbackEmail: String) {
        guard FirebaseApp.app() != nil else { return }

        Firestore.firestore().collection("users").document(uid).getDocument { [weak self] snapshot, _ in
            guard let self = self else { return }
            let profile = try? snapshot?.data(as: UserProfile.self)

            // Fallback role if an account was created manually in Firebase Console
            let inferredRole: UserRole = fallbackEmail.lowercased().contains("admin") ? .admin : .user
            let defaultName = fallbackEmail.components(separatedBy: "@").first?.capitalized ?? "Traveler"

            DispatchQueue.main.async {
                self.isDemoMode = false
                self.userId = uid
                self.userName = profile?.name ?? defaultName
                self.userEmail = profile?.email ?? fallbackEmail
                self.userRole = profile?.role ?? inferredRole
                self.isSignedIn = true
                self.isLoading = false
            }
        }
    }

    // MARK: - Sign Out
    func signOut() {
        if isDemoMode {
            isDemoMode = false
            userId = nil
            userName = ""
            userEmail = ""
            userRole = .user
            isSignedIn = false
            errorMessage = nil
            return
        }

        guard isFirebaseConfigured else { return }

        do {
            try Auth.auth().signOut()
            userId = nil
            userName = ""
            userEmail = ""
            userRole = .user
            isSignedIn = false
            errorMessage = nil
        } catch {
            errorMessage = "Sign Out Error: \(error.localizedDescription)"
        }
    }

    // MARK: - Offline Demo Mode (Prevents Crashes Before GoogleService-Info.plist Is Added)
    func enterDemoMode(as role: UserRole) {
        isDemoMode = true
        userRole = role
        userId = role == .admin ? "demo-admin" : "demo-user"
        userName = role == .admin ? "Admin Demo" : "Arafat Rahman"
        userEmail = role == .admin ? "admin@skybook.com" : "passenger@skybook.com"
        errorMessage = nil
        isSignedIn = true
    }
}
