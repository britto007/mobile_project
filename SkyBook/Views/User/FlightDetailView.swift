import SwiftUI

// MARK: - Flight Detail Screen with Cabin Selector & Live Fare Breakdown
struct FlightDetailView: View {
    let flight: Flight

    @State private var selectedCabin: CabinClass = .economy

    private var farePreview: (baseFare: Double, tax: Double, discount: Double, total: Double) {
        FareHelper.shared.calculateFare(flight: flight, cabin: selectedCabin, passengers: 1)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                FlightCardView(flight: flight)

                // Terminal & Aircraft Info
                VStack(alignment: .leading, spacing: 10) {
                    Text("Flight Schedule")
                        .font(.headline)

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Departure")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("\(flight.origin.city) (\(flight.origin.code))")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Text("Terminal \(flight.origin.terminal) • \(flight.formattedDepartureTime)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Arrival")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("\(flight.destination.city) (\(flight.destination.code))")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Text("Terminal \(flight.destination.terminal) • \(flight.formattedArrivalTime)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(14)

                // Cabin Class Selector
                VStack(alignment: .leading, spacing: 12) {
                    Text("Choose Cabin Class")
                        .font(.headline)

                    Picker("Cabin Class", selection: $selectedCabin) {
                        ForEach(CabinClass.allCases) { cabin in
                            Text(cabin.rawValue).tag(cabin)
                        }
                    }
                    .pickerStyle(.segmented)

                    ForEach(selectedCabin.perks, id: \.self) { perk in
                        Label(perk, systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(14)

                // Estimated Fare Breakdown (Lab 1: Tuple Fields)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Estimated Fare (1 Passenger)")
                        .font(.headline)

                    fareRow(label: "\(selectedCabin.rawValue) Fare", amount: farePreview.baseFare)
                    fareRow(label: "Airport Tax (12%)", amount: farePreview.tax)

                    if farePreview.discount > 0 {
                        HStack {
                            Text("Cabin Member Discount")
                                .font(.subheadline)
                                .foregroundStyle(.green)
                            Spacer()
                            Text("-\(FareHelper.shared.formatCurrency(farePreview.discount))")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.green)
                        }
                    }

                    Divider()

                    HStack {
                        Text("Estimated Total")
                            .font(.headline)
                        Spacer()
                        Text(FareHelper.shared.formatCurrency(farePreview.total))
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(.blue)
                    }
                }
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(14)

                // Continue to Booking Button
                if flight.isBookable {
                    NavigationLink(value: AppRoute.bookingForm(flight, selectedCabin)) {
                        Label("Select Seat & Book", systemImage: "arrow.right.circle.fill")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .cornerRadius(12)
                    }
                } else {
                    Text("This flight is currently \(flight.status.rawValue.lowercased()) and cannot be booked.")
                        .font(.subheadline)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(flight.flightNumber)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func fareRow(label: String, amount: Double) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(FareHelper.shared.formatCurrency(amount))
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

struct FlightDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            FlightDetailView(flight: Flight.sample)
        }
    }
}
