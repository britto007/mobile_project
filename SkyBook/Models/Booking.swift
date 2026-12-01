import Foundation
import SwiftUI
import FirebaseFirestore

// MARK: - Lab 1: Enum for Booking Lifecycle Status
enum BookingStatus: String, Codable, CaseIterable, Identifiable, Hashable {
    case confirmed = "Confirmed"
    case checkedIn = "Checked In"
    case cancelled = "Cancelled"

    var id: String { rawValue }

    var badgeColor: Color {
        switch self {
        case .confirmed:
            return .blue
        case .checkedIn:
            return .green
        case .cancelled:
            return .red
        }
    }

    var iconName: String {
        switch self {
        case .confirmed:
            return "checkmark.seal.fill"
        case .checkedIn:
            return "ticket.fill"
        case .cancelled:
            return "xmark.circle.fill"
        }
    }
}

// MARK: - Lab 4: Cloud Firestore Document Model (@DocumentID + Codable)
struct Booking: Identifiable, Codable, Hashable {
    @DocumentID var id: String?

    var userId: String
    var bookingReference: String
    var flightId: String
    var flightNumber: String
    var airlineName: String
    var originCode: String
    var originCity: String
    var destinationCode: String
    var destinationCity: String
    var departureTime: Date
    var passengerName: String
    var passengerEmail: String
    var cabinClass: CabinClass
    var seatNumber: String
    var passengerCount: Int
    var totalPrice: Double
    var specialRequest: String
    var status: BookingStatus
    var bookedAt: Date

    // Lab 1: Nil-Coalescing Operator (??) + Lab 2: Computed Properties
    /// Safe unique ID for SwiftUI ForEach even before Firestore assigns a document ID.
    var stableID: String {
        id ?? bookingReference
    }

    var routeSummary: String {
        "\(originCode) → \(destinationCode)"
    }

    var formattedTotal: String {
        FareHelper.shared.formatCurrency(totalPrice)
    }

    var formattedDeparture: String {
        Self.departureFormatter.string(from: departureTime)
    }

    private static let departureFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()

    static let sample = Booking(
        id: "demo-booking-1",
        userId: "demo-user",
        bookingReference: "SKY-4821",
        flightId: "FL-101",
        flightNumber: "BG-347",
        airlineName: "Biman Bangladesh",
        originCode: "DAC",
        originCity: "Dhaka",
        destinationCode: "DXB",
        destinationCity: "Dubai",
        departureTime: Date().addingTimeInterval(86400 * 5),
        passengerName: "Arafat Rahman",
        passengerEmail: "passenger@skybook.com",
        cabinClass: .economy,
        seatNumber: "3A",
        passengerCount: 1,
        totalPrice: 470.4,
        specialRequest: "Window seat & vegetarian meal",
        status: .confirmed,
        bookedAt: Date()
    )
}
