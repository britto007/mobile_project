import Foundation
import SwiftUI
import FirebaseCore
import FirebaseFirestore

// MARK: - Lab 4: Real-Time Cloud Firestore CRUD Manager (Bookings & Admin Flights)
final class FirestoreManager: ObservableObject {
    @Published var bookings: [Booking] = []
    @Published var adminFlights: [Flight] = []
    @Published var isLoadingBookings: Bool = false
    @Published var errorMessage: String? = nil

    private var bookingsListener: ListenerRegistration?
    private var flightsListener: ListenerRegistration?
    private var isDemoMode: Bool = false

    private var db: Firestore? {
        FirebaseApp.app() != nil ? Firestore.firestore() : nil
    }

    // MARK: - Computed Stats for Admin Dashboard (Lab 2)
    var totalRevenue: Double {
        var sum = 0.0
        for booking in bookings where booking.status != .cancelled {
            sum += booking.totalPrice
        }
        return sum
    }

    var confirmedCount: Int {
        bookings.filter { $0.status == .confirmed }.count
    }

    var checkedInCount: Int {
        bookings.filter { $0.status == .checkedIn }.count
    }

    // MARK: - Real-Time Snapshot Listeners (READ)
    func startListening(userId: String, role: UserRole, demoMode: Bool) {
        stopListening()
        self.isDemoMode = demoMode

        if demoMode || db == nil {
            seedDemoDataIfNeeded()
            return
        }

        listenToBookings(userId: userId, role: role)
        listenToAdminFlights()
    }

    private func listenToBookings(userId: String, role: UserRole) {
        guard let db = db else { return }
        isLoadingBookings = true

        // Admin sees ALL passenger bookings; Passenger sees only their own bookings.
        // Sorting is done in Swift so zero custom Firestore composite indexes are required!
        let query: Query = (role == .admin)
            ? db.collection("bookings")
            : db.collection("bookings").whereField("userId", isEqualTo: userId)

        bookingsListener = query.addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.isLoadingBookings = false
                if let error = error {
                    self.errorMessage = "Error loading bookings: \(error.localizedDescription)"
                    return
                }

                let decoded = snapshot?.documents.compactMap { document in
                    try? document.data(as: Booking.self)
                } ?? []

                self.bookings = decoded.sorted { $0.bookedAt > $1.bookedAt }
            }
        }
    }

    private func listenToAdminFlights() {
        guard let db = db else { return }

        flightsListener = db.collection("flights").addSnapshotListener { [weak self] snapshot, error in
            guard let self = self else { return }
            if let error = error {
                print("Error loading Firestore flights: \(error.localizedDescription)")
                return
            }

            let decoded = snapshot?.documents.compactMap { document in
                try? document.data(as: Flight.self)
            } ?? []

            DispatchQueue.main.async {
                self.adminFlights = decoded
            }
        }
    }

    func stopListening() {
        bookingsListener?.remove()
        bookingsListener = nil
        flightsListener?.remove()
        flightsListener = nil
        if !isDemoMode {
            bookings = []
        }
    }

    /// Returns all bookings for Admins, or only the signed-in passenger's bookings for Users.
    func visibleBookings(for userId: String?, role: UserRole) -> [Booking] {
        guard role == .user, let userId = userId else {
            return bookings
        }
        return bookings.filter { $0.userId == userId }
    }

    // MARK: - Booking CRUD: CREATE
    func addBooking(_ booking: Booking, completion: @escaping (Result<Booking, Error>) -> Void) {
        if isDemoMode || db == nil {
            var saved = booking
            saved.id = UUID().uuidString
            bookings.insert(saved, at: 0)
            completion(.success(saved))
            return
        }

        guard let db = db else { return }
        do {
            let docRef = try db.collection("bookings").addDocument(from: booking)
            var saved = booking
            saved.id = docRef.documentID
            completion(.success(saved))
        } catch {
            errorMessage = "Could not create booking: \(error.localizedDescription)"
            completion(.failure(error))
        }
    }

    // MARK: - Booking CRUD: UPDATE
    func updateBooking(_ booking: Booking) {
        if isDemoMode || db == nil {
            if let index = bookings.firstIndex(where: { $0.stableID == booking.stableID }) {
                bookings[index] = booking
            }
            return
        }

        guard let db = db, let bookingID = booking.id else { return }
        do {
            try db.collection("bookings").document(bookingID).setData(from: booking)
        } catch {
            errorMessage = "Could not update booking: \(error.localizedDescription)"
        }
    }

    // MARK: - Booking CRUD: DELETE
    func deleteBooking(_ booking: Booking) {
        if isDemoMode || db == nil {
            bookings.removeAll { $0.stableID == booking.stableID }
            return
        }

        guard let db = db, let bookingID = booking.id else { return }
        db.collection("bookings").document(bookingID).delete { [weak self] error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.errorMessage = "Could not cancel booking: \(error.localizedDescription)"
                }
            }
        }
    }

    // MARK: - Admin Flight CRUD (Create / Update / Delete)
    func saveFlight(_ flight: Flight) {
        var managedFlight = flight
        managedFlight.isAdminManaged = true

        if isDemoMode || db == nil {
            if let idx = adminFlights.firstIndex(where: { $0.id == managedFlight.id }) {
                adminFlights[idx] = managedFlight
            } else {
                adminFlights.insert(managedFlight, at: 0)
            }
            return
        }

        guard let db = db else { return }
        do {
            try db.collection("flights").document(managedFlight.id).setData(from: managedFlight)
        } catch {
            errorMessage = "Could not save flight: \(error.localizedDescription)"
        }
    }

    func deleteFlight(_ flight: Flight) {
        if isDemoMode || db == nil {
            adminFlights.removeAll { $0.id == flight.id }
            return
        }

        guard let db = db else { return }
        db.collection("flights").document(flight.id).delete { [weak self] error in
            if let error = error {
                DispatchQueue.main.async {
                    self?.errorMessage = "Could not delete flight: \(error.localizedDescription)"
                }
            }
        }
    }

    // MARK: - Demo Seed Data (Offline Mode Only)
    private func seedDemoDataIfNeeded() {
        guard bookings.isEmpty else { return }
        bookings = [
            Booking.sample,
            Booking(
                id: "demo-booking-2",
                userId: "demo-user-2",
                bookingReference: "SKY-7392",
                flightId: "FL-103",
                flightNumber: "SQ-447",
                airlineName: "Singapore Airlines",
                originCode: "DAC",
                originCity: "Dhaka",
                destinationCode: "SIN",
                destinationCity: "Singapore",
                departureTime: Date().addingTimeInterval(86400 * 7),
                passengerName: "Nusrat Jahan",
                passengerEmail: "nusrat@example.com",
                cabinClass: .business,
                seatNumber: "1B",
                passengerCount: 1,
                totalPrice: 871.4,
                specialRequest: "Extra pillow",
                status: .checkedIn,
                bookedAt: Date().addingTimeInterval(-3600)
            )
        ]
    }
}
