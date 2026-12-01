import SwiftUI

// MARK: - Lab 4: Firebase Authentication View (Passenger Sign In/Up + Fixed Admin Login)
struct AuthView: View {
    private enum AuthMode: String, CaseIterable, Identifiable {
        case signIn = "Sign In"
        case signUp = "Sign Up"
        case admin = "Admin"

        var id: String { rawValue }
    }

    @EnvironmentObject var authViewModel: AuthViewModel

    // Lab 3: View-local @State properties
    @State private var authMode: AuthMode = .signIn
    @State private var fullName = ""
    @State private var email = ""
    @State private var adminUsername = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerBanner

                VStack(spacing: 16) {
                    // Sign In / Sign Up / Admin Mode Switcher
                    Picker("Mode", selection: $authMode) {
                        ForEach(AuthMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    if authMode == .admin {
                        adminFields
                    } else {
                        passengerFields
                    }

                    // Error Message Banner
                    if let errorMessage = authViewModel.errorMessage {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.red)
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundStyle(.red)
                            Spacer()
                        }
                        .padding(10)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(10)
                    }

                    // Submit Button
                    Button {
                        handleSubmit()
                    } label: {
                        HStack {
                            if authViewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text(submitButtonTitle)
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(authMode == .admin ? Color.purple : Color.accentColor)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                    }
                    .disabled(authViewModel.isLoading)
                }
                .padding(20)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)

                // Safe Offline Demo Section when GoogleService-Info.plist is not yet added
                if !authViewModel.isFirebaseConfigured {
                    demoModeCard
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .onChange(of: authMode) { _ in
            authViewModel.errorMessage = nil
            password = ""
        }
    }

    private var submitButtonTitle: String {
        switch authMode {
        case .signIn:
            return "Sign In"
        case .signUp:
            return "Create Passenger Account"
        case .admin:
            return "Sign In as Admin"
        }
    }

    @ViewBuilder
    private var passengerFields: some View {
        if authMode == .signUp {
            VStack(alignment: .leading, spacing: 6) {
                Text("Full Name")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField("e.g., Arafat Rahman", text: $fullName)
                    .textFieldStyle(.roundedBorder)
            }
        }

        VStack(alignment: .leading, spacing: 6) {
            Text("Email Address")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField("name@example.com", text: $email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }

        VStack(alignment: .leading, spacing: 6) {
            Text("Password")
                .font(.caption)
                .foregroundStyle(.secondary)
            SecureField("Minimum 6 characters", text: $password)
                .textFieldStyle(.roundedBorder)
        }
    }

    @ViewBuilder
    private var adminFields: some View {
        Label("Authorized administrators only", systemImage: "shield.lefthalf.filled")
            .font(.caption)
            .foregroundStyle(.purple)
            .frame(maxWidth: .infinity, alignment: .leading)

        VStack(alignment: .leading, spacing: 6) {
            Text("Admin Username")
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField("Username", text: $adminUsername)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }

        VStack(alignment: .leading, spacing: 6) {
            Text("Admin Password")
                .font(.caption)
                .foregroundStyle(.secondary)
            SecureField("Enter admin password", text: $password)
                .textFieldStyle(.roundedBorder)
        }
    }

    private func handleSubmit() {
        switch authMode {
        case .signIn:
            authViewModel.signIn(email: email, password: password)
        case .signUp:
            authViewModel.signUp(name: fullName, email: email, password: password)
        case .admin:
            authViewModel.signInAsAdmin(username: adminUsername, password: password)
        }
    }

    private var headerBanner: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: authMode == .admin ? [.purple, .indigo] : [.blue, .cyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 78, height: 78)
                Image(systemName: authMode == .admin ? "shield.lefthalf.filled" : "airplane")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.white)
            }

            Text("SkyBook")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(authMode == .admin ? "Administrator Portal" : "SwiftUI Flight Booking & Management")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 16)
    }

    private var demoModeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Firebase Setup Notice", systemImage: "info.circle.fill")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.orange)

            Text("GoogleService-Info.plist is not added yet. You can add it from Firebase Console for live Auth & Firestore, or explore Offline Demo Mode right now:")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Button {
                    authViewModel.enterDemoMode(as: .user)
                } label: {
                    Label("Passenger Demo", systemImage: "person.fill")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.blue.opacity(0.12))
                        .foregroundStyle(.blue)
                        .cornerRadius(10)
                }

                Button {
                    authViewModel.enterDemoMode(as: .admin)
                } label: {
                    Label("Admin Demo", systemImage: "shield.lefthalf.filled")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Color.purple.opacity(0.12))
                        .foregroundStyle(.purple)
                        .cornerRadius(10)
                }
            }
        }
        .padding(16)
        .background(Color.orange.opacity(0.08))
        .cornerRadius(14)
    }
}

struct AuthView_Previews: PreviewProvider {
    static var previews: some View {
        AuthView()
            .environmentObject(AuthViewModel())
    }
}
