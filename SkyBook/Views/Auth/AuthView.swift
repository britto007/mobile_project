import SwiftUI

// MARK: - Lab 4: Firebase Authentication View (Passenger & Admin Login / Sign Up)
struct AuthView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    // Lab 3: View-local @State properties
    @State private var isSignUpMode = false
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var selectedRole: UserRole = .user

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerBanner

                VStack(spacing: 16) {
                    // Sign In / Sign Up Mode Switcher
                    Picker("Mode", selection: $isSignUpMode) {
                        Text("Sign In").tag(false)
                        Text("Sign Up").tag(true)
                    }
                    .pickerStyle(.segmented)

                    if isSignUpMode {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Full Name")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("e.g., Arafat Rahman", text: $fullName)
                                .textFieldStyle(.roundedBorder)
                        }

                        // Role Selector (Passenger vs. Admin)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Account Type")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Picker("Account Type", selection: $selectedRole) {
                                ForEach(UserRole.allCases) { role in
                                    Text(role.rawValue).tag(role)
                                }
                            }
                            .pickerStyle(.segmented)

                            Label(selectedRole.descriptionText, systemImage: selectedRole.iconName)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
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
                        if isSignUpMode {
                            authViewModel.signUp(
                                name: fullName,
                                email: email,
                                password: password,
                                role: selectedRole
                            )
                        } else {
                            authViewModel.signIn(email: email, password: password)
                        }
                    } label: {
                        HStack {
                            if authViewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text(isSignUpMode ? "Create \(selectedRole.rawValue) Account" : "Sign In")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.accentColor)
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
    }

    private var headerBanner: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .cyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 78, height: 78)
                Image(systemName: "airplane")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(.white)
            }

            Text("SkyBook")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("SwiftUI Flight Booking & Management")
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
