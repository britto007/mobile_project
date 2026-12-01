import Foundation

// MARK: - Lab 3: Typed Routes for SwiftUI NavigationStack
/// Hashable destinations used with `NavigationLink(value:)` and `.navigationDestination(for:)`.
enum AppRoute: Hashable {
    case flightDetail(Flight)
    case bookingForm(Flight, CabinClass)
    case boardingPass(Booking)
}
