import Foundation
import FirebaseFirestore

// MARK: - Lab 1: Enum with Raw Values & Exhaustive Switch
/// Defines the two login roles supported by SkyBook.
enum UserRole: String, Codable, CaseIterable, Identifiable, Hashable {
    case user = "Passenger"
    case admin = "Admin"

    var id: String { rawValue }

    // Lab 2: Computed Properties
    var iconName: String {
        switch self {
        case .user:
            return "person.fill"
        case .admin:
            return "shield.lefthalf.filled"
        }
    }

    var descriptionText: String {
        switch self {
        case .user:
            return "Search flights, book seats, and view boarding passes"
        case .admin:
            return "Manage flights, update flight statuses, and monitor all bookings"
        }
    }
}

// MARK: - Lab 2 & Lab 4: Value Type Struct + Firestore @DocumentID
/// Stored in Firestore under `users/{uid}` to remember whether an account is Admin or Passenger.
struct UserProfile: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var name: String
    var email: String
    var role: UserRole
    var createdAt: Date
}
