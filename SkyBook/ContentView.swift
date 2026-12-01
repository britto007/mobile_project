import SwiftUI

// MARK: - Root Role-Based Router (AuthView vs. Passenger Tabs vs. Admin Tabs)
struct ContentView: View {
    // States Topic: Reading shared ObservableObjects via @EnvironmentObject
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var firestoreManager: FirestoreManager

    var body: some View {
        Group {
            if authViewModel.isSignedIn {
                // Lab 1: Exhaustive Switch on UserRole Enum
                switch authViewModel.userRole {
                case .user:
                    UserTabView()
                case .admin:
                    AdminTabView()
                }
            } else {
                AuthView()
            }
        }
        .onAppear {
            syncFirestoreListeners()
        }
        .onChange(of: authViewModel.isSignedIn) { _ in
            syncFirestoreListeners()
        }
        .onChange(of: authViewModel.userRole) { _ in
            syncFirestoreListeners()
        }
    }

    private func syncFirestoreListeners() {
        if authViewModel.isSignedIn, let uid = authViewModel.userId {
            firestoreManager.startListening(
                userId: uid,
                role: authViewModel.userRole,
                demoMode: authViewModel.isDemoMode
            )
        } else {
            firestoreManager.stopListening()
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AuthViewModel())
            .environmentObject(FirestoreManager())
    }
}
