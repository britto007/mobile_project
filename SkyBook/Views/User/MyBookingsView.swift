import SwiftUI

// MARK: - Lab 4: Passenger Real-Time Firestore Bookings List (READ / UPDATE / DELETE)
struct MyBookingsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var firestoreManager: FirestoreManager

    @State private var bookingToEdit: Booking? = nil
    @State private var bookingToDelete: Booking? = nil

    private var myBookings: [Booking] {
        firestoreManager.visibleBookings(for: authViewModel.userId, role: .user)
    }

    var body: some View {
        NavigationStack {
            Group {
                if firestoreManager.isLoadingBookings {
                    ProgressView("Syncing your bookings...")
                } else if myBookings.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "ticket")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No Bookings Yet")
                            .font(.headline)
                        Text("Explore flights and book your first trip!")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(myBookings, id: \.stableID) { booking in
                            NavigationLink(value: AppRoute.boardingPass(booking)) {
                                bookingRow(booking)
                            }
                            // Lab 4: Swipe Actions for Firestore UPDATE & DELETE
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    bookingToDelete = booking
                                } label: {
                                    Label("Cancel", systemImage: "trash")
                                }

                                Button {
                                    bookingToEdit = booking
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("My Trips")
            .navigationDestination(for: AppRoute.self) { route in
                if case .boardingPass(let booking) = route {
                    BoardingPassView(booking: booking)
                }
            }
            // Edit Booking Sheet (Firestore UPDATE)
            .sheet(item: $bookingToEdit) { booking in
                EditBookingView(booking: booking, firestoreManager: firestoreManager)
            }
            // Confirm Delete Alert (Firestore DELETE)
            .alert(
                "Cancel Booking?",
                isPresented: Binding(
                    get: { bookingToDelete != nil },
                    set: { if !$0 { bookingToDelete = nil } }
                ),
                presenting: bookingToDelete
            ) { booking in
                Button("Keep Booking", role: .cancel) {
                    bookingToDelete = nil
                }
                Button("Delete Booking", role: .destructive) {
                    firestoreManager.deleteBooking(booking)
                    bookingToDelete = nil
                }
            } message: { booking in
                Text("This will permanently cancel booking \(booking.bookingReference) (\(booking.routeSummary)).")
            }
        }
    }

    private func bookingRow(_ booking: Booking) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(booking.routeSummary)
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

            Text("\(booking.airlineName) • \(booking.flightNumber) • Seat \(booking.seatNumber)")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Text("PNR: \(booking.bookingReference)")
                    .font(.caption2)
                    .monospaced()
                    .foregroundStyle(.secondary)
                Spacer()
                Text(booking.formattedTotal)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Edit Booking Sheet (@ObservedObject + Firestore UPDATE)
struct EditBookingView: View {
    let booking: Booking
    @ObservedObject var firestoreManager: FirestoreManager
    @Environment(\.dismiss) private var dismiss

    @State private var passengerName: String
    @State private var cabinClass: CabinClass
    @State private var seatNumber: String
    @State private var specialRequest: String

    init(booking: Booking, firestoreManager: FirestoreManager) {
        self.booking = booking
        self.firestoreManager = firestoreManager
        _passengerName = State(initialValue: booking.passengerName)
        _cabinClass = State(initialValue: booking.cabinClass)
        _seatNumber = State(initialValue: booking.seatNumber)
        _specialRequest = State(initialValue: booking.specialRequest)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Booking \(booking.bookingReference)")) {
                    TextField("Passenger Name", text: $passengerName)

                    Picker("Cabin Class", selection: $cabinClass) {
                        ForEach(CabinClass.allCases) { cabin in
                            Text(cabin.rawValue).tag(cabin)
                        }
                    }

                    TextField("Special Request", text: $specialRequest)
                }

                Section(header: Text("Change Seat (Current: \(seatNumber))")) {
                    SeatPickerView(selectedSeat: $seatNumber)
                        .padding(.vertical, 4)
                }

                Section {
                    Button("Save Changes") {
                        var updated = booking
                        updated.passengerName = passengerName.trimmingCharacters(in: .whitespacesAndNewlines)
                        updated.cabinClass = cabinClass
                        updated.seatNumber = seatNumber
                        updated.specialRequest = specialRequest.trimmingCharacters(in: .whitespacesAndNewlines)
                        firestoreManager.updateBooking(updated)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(passengerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationTitle("Edit Booking")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

struct MyBookingsView_Previews: PreviewProvider {
    static var previews: some View {
        MyBookingsView()
            .environmentObject(AuthViewModel())
            .environmentObject(FirestoreManager())
    }
}
