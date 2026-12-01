import SwiftUI

// MARK: - Admin All-Passenger Bookings Monitor (Real-Time Firestore Status Update & Delete)
struct AdminBookingsView: View {
    @EnvironmentObject var firestoreManager: FirestoreManager

    @State private var selectedStatusFilter: String = "All"
    @State private var bookingToDelete: Booking? = nil

    private let filterOptions = ["All", "Confirmed", "Checked In", "Cancelled"]

    private var filteredBookings: [Booking] {
        if selectedStatusFilter == "All" {
            return firestoreManager.bookings
        }
        return firestoreManager.bookings.filter { $0.status.rawValue == selectedStatusFilter }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Status Filter", selection: $selectedStatusFilter) {
                    ForEach(filterOptions, id: \.self) { label in
                        Text(label).tag(label)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                if filteredBookings.isEmpty {
                    Spacer()
                    VStack(spacing: 10) {
                        Image(systemName: "tray")
                            .font(.system(size: 44))
                            .foregroundStyle(.secondary)
                        Text("No Bookings Found")
                            .font(.headline)
                        Text("Bookings matching \"\(selectedStatusFilter)\" will appear here live.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                } else {
                    List {
                        Section(footer: Text("Swipe right to Check In, swipe left to Cancel or Delete, or tap a row to inspect the Boarding Pass.")) {
                            ForEach(filteredBookings, id: \.stableID) { booking in
                                NavigationLink(value: AppRoute.boardingPass(booking)) {
                                    adminBookingRow(booking)
                                }
                                // Swipe Right to Check In Passenger
                                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                    Button {
                                        updateStatus(of: booking, to: .checkedIn)
                                    } label: {
                                        Label("Check In", systemImage: "checkmark.seal.fill")
                                    }
                                    .tint(.green)
                                }
                                // Swipe Left to Cancel or Delete Booking
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        bookingToDelete = booking
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }

                                    Button {
                                        updateStatus(of: booking, to: .cancelled)
                                    } label: {
                                        Label("Cancel", systemImage: "xmark.circle")
                                    }
                                    .tint(.orange)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("All Bookings")
            .navigationDestination(for: AppRoute.self) { route in
                if case .boardingPass(let booking) = route {
                    BoardingPassView(booking: booking)
                }
            }
            .alert(
                "Delete Booking Record?",
                isPresented: Binding(
                    get: { bookingToDelete != nil },
                    set: { if !$0 { bookingToDelete = nil } }
                ),
                presenting: bookingToDelete
            ) { booking in
                Button("Keep", role: .cancel) {
                    bookingToDelete = nil
                }
                Button("Delete Permanently", role: .destructive) {
                    firestoreManager.deleteBooking(booking)
                    bookingToDelete = nil
                }
            } message: { booking in
                Text("Remove \(booking.passengerName)'s booking (\(booking.bookingReference)) from Firestore?")
            }
        }
    }

    private func adminBookingRow(_ booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(booking.passengerName)
                    .font(.headline)
                Spacer()
                Text(booking.status.rawValue)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(booking.status.badgeColor.opacity(0.15))
                    .foregroundStyle(booking.status.badgeColor)
                    .cornerRadius(6)
            }

            Text("\(booking.routeSummary) • \(booking.flightNumber) • \(booking.cabinClass.rawValue) • Seat \(booking.seatNumber)")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Text("PNR: \(booking.bookingReference) • \(booking.passengerEmail)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                Text(booking.formattedTotal)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)
            }
        }
        .padding(.vertical, 4)
    }

    private func updateStatus(of booking: Booking, to newStatus: BookingStatus) {
        var updated = booking
        updated.status = newStatus
        firestoreManager.updateBooking(updated)
    }
}

struct AdminBookingsView_Previews: PreviewProvider {
    static var previews: some View {
        AdminBookingsView()
            .environmentObject(FirestoreManager())
    }
}
