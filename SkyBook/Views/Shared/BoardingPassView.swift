import SwiftUI

// MARK: - Digital Boarding Pass View (Shared by Passenger & Admin)
struct BoardingPassView: View {
    let booking: Booking
    var onBackToFlights: (() -> Void)? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 0) {
                    // Ticket Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("SKYBOOK BOARDING PASS")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .tracking(1.2)
                                .foregroundStyle(.white.opacity(0.85))
                            Text(booking.airlineName)
                                .font(.headline)
                                .foregroundStyle(.white)
                        }

                        Spacer()

                        Text(booking.flightNumber)
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.white.opacity(0.2))
                            .foregroundStyle(.white)
                            .cornerRadius(8)
                    }
                    .padding(18)
                    .background(
                        LinearGradient(
                            colors: [.blue, .indigo],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                    // Route Section
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(booking.originCode)
                                    .font(.system(size: 32, weight: .heavy))
                                Text(booking.originCity)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "airplane")
                                .font(.title2)
                                .foregroundStyle(.blue)

                            Spacer()

                            VStack(alignment: .trailing, spacing: 4) {
                                Text(booking.destinationCode)
                                    .font(.system(size: 32, weight: .heavy))
                                Text(booking.destinationCity)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Divider()

                        // Passenger & Seat Grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            passField(title: "PASSENGER", value: booking.passengerName)
                            passField(title: "BOOKING REF (PNR)", value: booking.bookingReference)
                            passField(title: "SEAT", value: booking.seatNumber)
                            passField(title: "CABIN CLASS", value: booking.cabinClass.rawValue)
                            passField(title: "DEPARTURE", value: booking.formattedDeparture)
                            passField(title: "PASSENGERS", value: "\(booking.passengerCount)")
                        }

                        if !booking.specialRequest.isEmpty {
                            HStack {
                                Label("Note: \(booking.specialRequest)", systemImage: "text.bubble")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                            }
                        }

                        Divider()

                        // Status & Total Fare
                        HStack {
                            Label(booking.status.rawValue, systemImage: booking.status.iconName)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(booking.status.badgeColor.opacity(0.15))
                                .foregroundStyle(booking.status.badgeColor)
                                .cornerRadius(8)

                            Spacer()

                            Text("Total Paid: \(booking.formattedTotal)")
                                .font(.subheadline)
                                .fontWeight(.bold)
                        }

                        // Decorative Barcode Strip (Lab 1: Range 0..<28)
                        HStack(spacing: 3) {
                            ForEach(0..<28, id: \.self) { idx in
                                Rectangle()
                                    .fill(Color.primary.opacity(idx % 3 == 0 ? 0.85 : 0.45))
                                    .frame(width: idx % 4 == 0 ? 4 : 2, height: 44)
                            }
                        }
                        .padding(.top, 6)

                        Text(booking.bookingReference)
                            .font(.caption2)
                            .monospaced()
                            .foregroundStyle(.secondary)
                    }
                    .padding(18)
                    .background(Color(.secondarySystemGroupedBackground))
                }
                .cornerRadius(18)
                .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)

                if let onBackToFlights = onBackToFlights {
                    Button {
                        onBackToFlights()
                    } label: {
                        Label("Back to Flights", systemImage: "airplane.departure")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Boarding Pass")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func passField(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct BoardingPassView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            BoardingPassView(booking: Booking.sample)
        }
    }
}
