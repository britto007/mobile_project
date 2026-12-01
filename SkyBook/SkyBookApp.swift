import SwiftUI
import FirebaseCore

// MARK: - App Entry Point (Lab 4: Firebase Initialization + @StateObject / @EnvironmentObject)
@main
struct SkyBookApp: App {
    // States Topic: @StateObject creates and owns app-wide ViewModels once
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var firestoreManager = FirestoreManager()

    init() {
        // Safely configure Firebase only if GoogleService-Info.plist has been added to the bundle.
        // This prevents crashes in Xcode Previews or before Firebase Console setup.
        if Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil {
            FirebaseApp.configure()
        } else {
            print("SkyBook Notice: GoogleService-Info.plist not found. Demo Mode is available.")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                // States Topic: Inject shared ViewModels into the SwiftUI environment
                .environmentObject(authViewModel)
                .environmentObject(firestoreManager)
        }
    }
}
