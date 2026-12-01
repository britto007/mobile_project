import SwiftUI

// MARK: - Admin Overview Dashboard (KPI Summary Cards + Recent Activity)
struct AdminDashboardView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var firestoreManager: FirestoreManager
    @StateObject private var flightViewModel = FlightViewModel()

    @State private var showingAddFlight = false

    private var totalFlightsCount: Int {
        flightViewModel.mergedFlights(with: firestoreManager.adminFlights).count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // Welcome Banner
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Admin Control Center")
                                .font(.title3)
                                .fontWeight(.bold)
                            Text("Welcome back, \(authViewModel.userName.isEmpty ? "Admin" : authViewModel.userName)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.largeTitle)
                            .foregroundStyle(.purple)
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(14)

                    // 2x2 KPI Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        kpiCard(
                            title: "Total Flights",
                            value: "\(totalFlightsCount)",
                            icon: "airplane",
                            color: .blue
                        )
                        kpiCard(
                            title: "Total Bookings",
                            value: "\(firestoreManager.bookings.count)",
                            icon: "ticket.fill",
                            color: .indigo
                        )
                        kpiCard(
                            title: "Checked In",
                            value: "\(firestoreManager.checkedInCount)",
                            icon: "checkmark.seal.fill",
                            color: .green
                        )
                        kpiCard(
                            title: "Total Revenue",
                            value: FareHelper.shared.formatCurrency(firestoreManager.totalRevenue),
                            icon: "dollarsign.circle.fill",
                            color: .orange
                        )
                    }

                    // Quick Action Button
                    Button {
                        showingAddFlight = true
                    } label: {
                        Label("Add New Flight to Schedule", systemImage: "plus.circle.fill")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.purple)
                            .foregroundStyle(.white)
                            .cornerRadius(12)
                    }

                    // Recent Bookings Section
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Recent Passenger Bookings")
                            .font(.headline)

                        if firestoreManager.bookings.isEmpty {
                            Text("No passenger bookings recorded yet.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(12)
                        } else {
                            ForEach(Array(firestoreManager.bookings.prefix(4)), id: \.stableID) { booking in
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(booking.passengerName)
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                        Text("\(booking.routeSummary) • \(booking.flightNumber) • Seat \(booking.seatNumber)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 3) {
                                        Text(booking.formattedTotal)
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                        Text(booking.status.rawValue)
                                            .font(.caption2)
                                            .fontWeight(.semibold)
                                            .foregroundStyle(booking.status.badgeColor)
                                    }
                                }
                                .padding(12)
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(12)
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Admin Dashboard")
            .sheet(isPresented: $showingAddFlight) {
                AddEditFlightView(existingFlight: nil, firestoreManager: firestoreManager)
            }
            .onAppear {
                if flightViewModel.catalogFlights.isEmpty {
                    flightViewModel.loadJSONFlights(preferLocalOnly: true)
                }
            }
        }
    }

    private func kpiCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(color)
                Spacer()
            }
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
    }
}

struct AdminDashboardView_Previews: PreviewProvider {
    static var previews: some View {
        AdminDashboardView()
            .environmentObject(AuthViewModel())
            .environmentObject(FirestoreManager())
    }
}
