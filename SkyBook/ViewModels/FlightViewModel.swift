import Foundation
import SwiftUI

enum FlightSortOption: String, CaseIterable, Identifiable {
    case priceLowToHigh = "Lowest Price"
    case priceHighToLow = "Highest Price"
    case shortestDuration = "Shortest Flight"
    case earliestDeparture = "Earliest"

    var id: String { rawValue }
}

// MARK: - ViewModel for JSON Flight Loading, Searching, Filtering & Sorting
final class FlightViewModel: ObservableObject {
    @Published var catalogFlights: [Flight] = []
    @Published var searchText: String = ""
    @Published var selectedOrigin: String = "All"
    @Published var maxPrice: Double = 1500
    @Published var directOnly: Bool = false
    @Published var sortOption: FlightSortOption = .priceLowToHigh
    @Published var dataSource: FlightDataSource = .localBundle
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private let flightService = FlightService()

    var activeFilterCount: Int {
        var count = 0
        if selectedOrigin != "All" { count += 1 }
        if maxPrice < 1500 { count += 1 }
        if directOnly { count += 1 }
        if sortOption != .priceLowToHigh { count += 1 }
        return count
    }

    func loadJSONFlights(preferLocalOnly: Bool = false) {
        isLoading = true
        errorMessage = nil

        // Lab 1: Trailing Closure Syntax
        flightService.loadFlights(preferLocalOnly: preferLocalOnly) { [weak self] result in
            guard let self = self else { return }
            self.isLoading = false
            switch result {
            case .success(let payload):
                self.catalogFlights = payload.flights
                self.dataSource = payload.source
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }

    /// Merges JSON catalog flights with live Admin flights from Firestore.
    /// If an Admin edits a JSON flight (same ID), the Firestore update overrides it.
    func mergedFlights(with adminFlights: [Flight]) -> [Flight] {
        var combined: [String: Flight] = [:]
        for flight in catalogFlights {
            combined[flight.id] = flight
        }
        for adminFlight in adminFlights {
            combined[adminFlight.id] = adminFlight
        }
        return Array(combined.values)
    }

    func availableOrigins(adminFlights: [Flight]) -> [String] {
        let codes = Set(mergedFlights(with: adminFlights).map { $0.origin.code })
        return ["All"] + codes.sorted()
    }

    func filteredFlights(adminFlights: [Flight]) -> [Flight] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        // Lab 1: Higher-Order Filter Closure
        let filtered = mergedFlights(with: adminFlights).filter { flight in
            let matchesQuery: Bool
            if query.isEmpty {
                matchesQuery = true
            } else {
                matchesQuery =
                    flight.airline.name.lowercased().contains(query) ||
                    flight.flightNumber.lowercased().contains(query) ||
                    flight.origin.city.lowercased().contains(query) ||
                    flight.origin.code.lowercased().contains(query) ||
                    flight.destination.city.lowercased().contains(query) ||
                    flight.destination.code.lowercased().contains(query)
            }

            let matchesOrigin = (selectedOrigin == "All") || (flight.origin.code == selectedOrigin)
            let matchesPrice = flight.basePrice <= maxPrice
            let matchesStops = !directOnly || flight.stops == 0

            return matchesQuery && matchesOrigin && matchesPrice && matchesStops
        }

        // Lab 1: Exhaustive Switch + Sorting Closures
        switch sortOption {
        case .priceLowToHigh:
            return filtered.sorted { $0.basePrice < $1.basePrice }
        case .priceHighToLow:
            return filtered.sorted { $0.basePrice > $1.basePrice }
        case .shortestDuration:
            return filtered.sorted { $0.durationMinutes < $1.durationMinutes }
        case .earliestDeparture:
            return filtered.sorted { $0.departureTime < $1.departureTime }
        }
    }

    func resetFilters() {
        selectedOrigin = "All"
        maxPrice = 1500
        directOnly = false
        sortOption = .priceLowToHigh
    }
}
