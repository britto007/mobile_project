import Foundation
import SwiftUI

// MARK: - Lab 2: Custom Protocol
/// Blueprint for any travel item whose fare scales by cabin class and passenger count.
protocol PriceCalculable {
    var basePrice: Double { get }
    func price(for cabin: CabinClass, passengers: Int) -> Double
}

// MARK: - Lab 1: Enums & Exhaustive Switch
enum CabinClass: String, Codable, CaseIterable, Identifiable, Hashable {
    case economy = "Economy"
    case business = "Business"
    case first = "First Class"

    var id: String { rawValue }

    var priceMultiplier: Double {
        switch self {
        case .economy:
            return 1.0
        case .business:
            return 2.1
        case .first:
            return 3.2
        }
    }

    var baggageKg: Int {
        switch self {
        case .economy:
            return 20
        case .business:
            return 35
        case .first:
            return 50
        }
    }

    var iconName: String {
        switch self {
        case .economy:
            return "chair.fill"
        case .business:
            return "briefcase.fill"
        case .first:
            return "crown.fill"
        }
    }

    var perks: [String] {
        switch self {
        case .economy:
            return ["Standard cabin seat", "20 kg checked baggage", "Complimentary snack"]
        case .business:
            return ["Extra legroom & lounge access", "35 kg checked baggage", "Priority boarding & hot meal"]
        case .first:
            return ["Private suite & VIP lounge", "50 kg checked baggage", "Chauffeur & gourmet dining"]
        }
    }
}

enum FlightStatus: String, Codable, CaseIterable, Identifiable, Hashable {
    case onTime = "On Time"
    case delayed = "Delayed"
    case cancelled = "Cancelled"

    var id: String { rawValue }

    var badgeColor: Color {
        switch self {
        case .onTime:
            return .green
        case .delayed:
            return .orange
        case .cancelled:
            return .red
        }
    }

    var iconName: String {
        switch self {
        case .onTime:
            return "checkmark.circle.fill"
        case .delayed:
            return "clock.badge.exclamationmark"
        case .cancelled:
            return "xmark.octagon.fill"
        }
    }
}

// MARK: - JSON Parsing Models (Codable + Custom CodingKeys)
struct FlightCatalog: Codable {
    let catalogVersion: String
    let lastUpdated: Date
    let flights: [Flight]

    enum CodingKeys: String, CodingKey {
        case catalogVersion = "catalog_version"
        case lastUpdated = "last_updated"
        case flights
    }
}

struct Airline: Codable, Hashable {
    var code: String
    var name: String
    var logoSymbol: String

    enum CodingKeys: String, CodingKey {
        case code
        case name
        case logoSymbol = "logo_symbol"
    }
}

struct Airport: Codable, Hashable {
    var code: String
    var city: String
    var country: String
    var terminal: String
}

// MARK: - Main Flight Model (Struct Value Type conforming to PriceCalculable)
struct Flight: Identifiable, Codable, Hashable, PriceCalculable {
    // Lab 2: Type (static) Properties
    static let taxRate: Double = 0.12

    // Lab 2: Stored Properties
    var id: String
    var flightNumber: String
    var airline: Airline
    var origin: Airport
    var destination: Airport
    var departureTime: Date
    var arrivalTime: Date
    var durationMinutes: Int
    var basePrice: Double
    var seatsAvailable: Int
    var stops: Int
    var status: FlightStatus
    var isAdminManaged: Bool?

    enum CodingKeys: String, CodingKey {
        case id
        case flightNumber = "flight_number"
        case airline
        case origin
        case destination
        case departureTime = "departure_time"
        case arrivalTime = "arrival_time"
        case durationMinutes = "duration_minutes"
        case basePrice = "base_price"
        case seatsAvailable = "seats_available"
        case stops
        case status
        case isAdminManaged = "is_admin_managed"
    }

    // Lab 2: Computed Properties
    var routeCode: String {
        "\(origin.code) → \(destination.code)"
    }

    var formattedDuration: String {
        let hours = durationMinutes / 60
        let mins = durationMinutes % 60
        return hours > 0 ? "\(hours)h \(mins)m" : "\(mins)m"
    }

    var stopsText: String {
        switch stops {
        case 0:
            return "Direct"
        case 1:
            return "1 Stop"
        default:
            return "\(stops) Stops"
        }
    }

    var formattedDepartureTime: String {
        Self.timeFormatter.string(from: departureTime)
    }

    var formattedArrivalTime: String {
        Self.timeFormatter.string(from: arrivalTime)
    }

    var formattedDate: String {
        Self.dateFormatter.string(from: departureTime)
    }

    var isBookable: Bool {
        status != .cancelled && seatsAvailable > 0
    }

    // Protocol Requirement (PriceCalculable)
    func price(for cabin: CabinClass, passengers: Int) -> Double {
        basePrice * cabin.priceMultiplier * Double(max(1, passengers))
    }

    // Shared Formatters (Type Properties)
    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }()

    static let sample = Flight(
        id: "FL-101",
        flightNumber: "BG-347",
        airline: Airline(code: "BG", name: "Biman Bangladesh", logoSymbol: "airplane.circle.fill"),
        origin: Airport(code: "DAC", city: "Dhaka", country: "Bangladesh", terminal: "T2"),
        destination: Airport(code: "DXB", city: "Dubai", country: "UAE", terminal: "T1"),
        departureTime: Date().addingTimeInterval(86400 * 5),
        arrivalTime: Date().addingTimeInterval(86400 * 5 + 18900),
        durationMinutes: 315,
        basePrice: 420,
        seatsAvailable: 18,
        stops: 0,
        status: .onTime,
        isAdminManaged: false
    )
}
