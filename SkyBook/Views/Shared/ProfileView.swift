import SwiftUI

// MARK: - Shared Profile & Sign Out View (Passenger & Admin)
struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var firestoreManager: FirestoreManager

    private var userBookings: [Booking] {
        firestoreManager.visibleBookings(for: authViewModel.userId, role: authViewModel.userRole)
    }

    private var totalSpend: Double {
        userBookings
            .filter { $0.status != .cancelled }
            .reduce(0) { $0 + $1.totalPrice }
    }

    var body: some View {
        NavigationStack {
            List {
                // Account Header Section
                Section {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(authViewModel.userRole == .admin ? Color.purple.opacity(0.18) : Color.blue.opacity(0.18))
                                .frame(width: 58, height: 58)
                            Image(systemName: authViewModel.userRole.iconName)
                                .font(.title2)
                                .foregroundStyle(authViewModel.userRole == .admin ? .purple : .blue)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(authViewModel.userName.isEmpty ? "SkyBook User" : authViewModel.userName)
                                .font(.headline)
                            Text(authViewModel.userEmail)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(authViewModel.userRole.rawValue)
                                .font(.caption2)
                                .fontWeight(.bold)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background((authViewModel.userRole == .admin ? Color.purple : Color.blue).opacity(0.15))
                                .foregroundStyle(authViewModel.userRole == .admin ? .purple : .blue)
                                .cornerRadius(6)
                        }
                    }
                    .padding(.vertical, 6)
                }

                // Role-Aware Activity Summary
                Section(header: Text("Account Summary")) {
                    HStack {
                        Label(
                            authViewModel.userRole == .admin ? "Total System Bookings" : "My Bookings",
                            systemImage: "ticket"
                        )
                        Spacer()
                        Text("\(userBookings.count)")
                            .fontWeight(.semibold)
                    }

                    HStack {
                        Label(
                            authViewModel.userRole == .admin ? "Total Revenue" : "Total Spent",
                            systemImage: "dollarsign.circle"
                        )
                        Spacer()
                        Text(FareHelper.shared.formatCurrency(totalSpend))
                            .fontWeight(.semibold)
                    }

                    HStack {
                        Label("Backend Mode", systemImage: "flame.fill")
                        Spacer()
                        Text(authViewModel.isDemoMode ? "Offline Demo" : "Firebase Live")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(authViewModel.isDemoMode ? .orange : .green)
                    }
                }

                // Sign Out Section (Lab 4)
                Section {
                    Button(role: .destructive) {
                        authViewModel.signOut()
                    } label: {
                        HStack {
                            Spacer()
                            Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .environmentObject(AuthViewModel())
            .environmentObject(FirestoreManager())
    }
}
