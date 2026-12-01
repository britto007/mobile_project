import SwiftUI

// MARK: - Lab 2: Reusable SwiftUI Struct Card View
struct FlightCardView: View {
    let flight: Flight

    var body: some View {
        VStack(spacing: 12) {
            // Top Row: Airline, Flight Number & Status Badge
            HStack {
                Label(flight.airline.name, systemImage: flight.airline.logoSymbol)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                Text("• \(flight.flightNumber)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(flight.status.rawValue)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(flight.status.badgeColor.opacity(0.15))
                    .foregroundStyle(flight.status.badgeColor)
                    .cornerRadius(8)
            }

            // Middle Row: Origin -> Airplane Arc -> Destination
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(flight.formattedDepartureTime)
                        .font(.title3)
                        .fontWeight(.bold)
                    Text(flight.origin.code)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.blue)
                    Text(flight.origin.city)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(spacing: 4) {
                    Text(flight.formattedDuration)
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.blue.opacity(0.5))
                            .frame(width: 6, height: 6)
                        Rectangle()
                            .fill(Color.blue.opacity(0.3))
                            .frame(height: 1.5)
                        Image(systemName: "airplane")
                            .font(.caption)
                            .foregroundStyle(.blue)
                        Rectangle()
                            .fill(Color.blue.opacity(0.3))
                            .frame(height: 1.5)
                        Circle()
                            .fill(Color.blue.opacity(0.5))
                            .frame(width: 6, height: 6)
                    }

                    Text(flight.stopsText)
                        .font(.caption2)
                        .foregroundStyle(flight.stops == 0 ? .green : .orange)
                }
                .frame(maxWidth: 130)

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(flight.formattedArrivalTime)
                        .font(.title3)
                        .fontWeight(.bold)
                    Text(flight.destination.code)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.blue)
                    Text(flight.destination.city)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            // Bottom Row: Date, Haul Category, Seats & Base Fare
            HStack {
                Label(flight.formattedDate, systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("• \(FareHelper.shared.haulCategory(durationMinutes: flight.durationMinutes))")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                VStack(alignment: .trailing, spacing: 1) {
                    Text(FareHelper.shared.formatCurrency(flight.basePrice))
                        .font(.headline)
                        .foregroundStyle(.blue)
                    Text("\(flight.seatsAvailable) seats left")
                        .font(.caption2)
                        .foregroundStyle(flight.seatsAvailable < 10 ? .orange : .secondary)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}

struct FlightCardView_Previews: PreviewProvider {
    static var previews: some View {
        FlightCardView(flight: Flight.sample)
            .padding()
            .background(Color(.systemGroupedBackground))
    }
}
