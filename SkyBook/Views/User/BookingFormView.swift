import SwiftUI

// MARK: - Booking Form (@ObservedObject + @Binding Seat Picker + Firestore CREATE)
struct BookingFormView: View {
    let flight: Flight
    let cabinClass: CabinClass

    // States Topic: @ObservedObject observes a ViewModel owned by an ancestor
    @ObservedObject var firestoreManager: FirestoreManager
    @EnvironmentObject var authViewModel: AuthViewModel
    @Binding var navigationPath: NavigationPath

    // Lab 3: Local @State properties for user inputs
    @State private var passengerName: String = ""
    @State private var passengerCount: Int = 1
    @State private var selectedSeat: String = "2A"
    @State private var promoCode: String = ""
    @State private var includeExtraBaggage: Bool = false
    @State private var includePriorityBoarding: Bool = false
    @State private var specialRequest: String = ""
    @State private var isSubmitting: Bool = false
    @State private var validationMessage: String? = nil

    private var extraFees: Double {
        // Lab 1: Calling Variadic Parameter Function
        FareHelper.shared.sumExtraFees(
            includeExtraBaggage ? FareHelper.extraBaggageFee : 0,
            includePriorityBoarding ? FareHelper.priorityBoardingFee : 0
        )
    }

    private var fareBreakdown: (baseFare: Double, tax: Double, discount: Double, total: Double) {
        FareHelper.shared.calculateFare(
            flight: flight,
            cabin: cabinClass,
            passengers: passengerCount,
            promoCode: promoCode,
            extras: extraFees
        )
    }

    var body: some View {
        Form {
            // Flight Summary Section
            Section(header: Text("Selected Flight")) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("\(flight.airline.name) • \(flight.flightNumber)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Text("\(flight.routeCode) • \(flight.formattedDate)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(cabinClass.rawValue)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.12))
                        .foregroundStyle(.blue)
                        .cornerRadius(6)
                }
            }

            // Passenger Details Section
            Section(header: Text("Passenger Information")) {
                TextField("Primary Passenger Full Name", text: $passengerName)

                Stepper("Passengers: \(passengerCount)", value: $passengerCount, in: 1...min(4, max(1, flight.seatsAvailable)))

                TextField("Special Request (optional, e.g., Halal meal)", text: $specialRequest)
            }

            // Interactive Seat Map Section (Lab 3: @Binding)
            Section(header: Text("Choose Your Seat (Selected: \(selectedSeat))")) {
                SeatPickerView(selectedSeat: $selectedSeat)
                    .padding(.vertical, 6)
            }

            // Add-ons & Promo Code
            Section(header: Text("Add-ons & Promo Code")) {
                Toggle("Extra 15 kg Baggage (+\(FareHelper.shared.formatCurrency(FareHelper.extraBaggageFee)))", isOn: $includeExtraBaggage)
                Toggle("Priority Boarding (+\(FareHelper.shared.formatCurrency(FareHelper.priorityBoardingFee)))", isOn: $includePriorityBoarding)
                TextField("Promo Code (Try SKY10)", text: $promoCode)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
            }

            // Price Breakdown Section
            Section(header: Text("Price Summary")) {
                priceRow("Base Fare (\(passengerCount)x)", value: fareBreakdown.baseFare)
                priceRow("Tax (12%)", value: fareBreakdown.tax)
                if extraFees > 0 {
                    priceRow("Add-on Extras", value: extraFees)
                }
                if fareBreakdown.discount > 0 {
                    HStack {
                        Text("Discounts Applied")
                            .foregroundStyle(.green)
                        Spacer()
                        Text("-\(FareHelper.shared.formatCurrency(fareBreakdown.discount))")
                            .foregroundStyle(.green)
                            .fontWeight(.semibold)
                    }
                }
                HStack {
                    Text("Total Payable")
                        .font(.headline)
                    Spacer()
                    Text(FareHelper.shared.formatCurrency(fareBreakdown.total))
                        .font(.headline)
                        .foregroundStyle(.blue)
                }
            }

            if let validationMessage = validationMessage {
                Section {
                    Text(validationMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            // Confirm & Save to Firestore Button
            Section {
                Button {
                    confirmBooking()
                } label: {
                    HStack {
                        Spacer()
                        if isSubmitting {
                            ProgressView()
                        } else {
                            Label("Confirm & Save Booking", systemImage: "checkmark.seal.fill")
                                .fontWeight(.semibold)
                        }
                        Spacer()
                    }
                }
                .disabled(isSubmitting)
            }
        }
        .navigationTitle("Book Flight")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if passengerName.isEmpty {
                passengerName = authViewModel.userName
            }
        }
    }

    private func priceRow(_ label: String, value: Double) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(FareHelper.shared.formatCurrency(value))
        }
    }

    private func confirmBooking() {
        let trimmedName = passengerName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            validationMessage = "Please enter the passenger's full name."
            return
        }

        validationMessage = nil
        isSubmitting = true

        let newBooking = Booking(
            id: nil,
            userId: authViewModel.userId ?? "demo-user",
            bookingReference: FareHelper.shared.generateBookingReference(),
            flightId: flight.id,
            flightNumber: flight.flightNumber,
            airlineName: flight.airline.name,
            originCode: flight.origin.code,
            originCity: flight.origin.city,
            destinationCode: flight.destination.code,
            destinationCity: flight.destination.city,
            departureTime: flight.departureTime,
            passengerName: trimmedName,
            passengerEmail: authViewModel.userEmail,
            cabinClass: cabinClass,
            seatNumber: selectedSeat,
            passengerCount: passengerCount,
            totalPrice: fareBreakdown.total,
            specialRequest: specialRequest.trimmingCharacters(in: .whitespacesAndNewlines),
            status: .confirmed,
            bookedAt: Date()
        )

        // Lab 4: Firestore CREATE + Lab 3: Programmatic NavigationStack Push
        firestoreManager.addBooking(newBooking) { result in
            isSubmitting = false
            switch result {
            case .success(let savedBooking):
                navigationPath.append(AppRoute.boardingPass(savedBooking))
            case .failure(let error):
                validationMessage = error.localizedDescription
            }
        }
    }
}

// MARK: - Lab 1 (Closed Range 1...6) + Lab 3 (@Binding) Interactive Seat Picker
struct SeatPickerView: View {
    @Binding var selectedSeat: String

    private let columns = ["A", "B", "C", "D"]
    private let occupiedSeats: Set<String> = ["1B", "2C", "4A", "5D"]

    var body: some View {
        VStack(spacing: 10) {
            // Legend
            HStack(spacing: 16) {
                legendDot(color: Color.blue.opacity(0.15), label: "Available")
                legendDot(color: .blue, label: "Selected")
                legendDot(color: Color.gray.opacity(0.35), label: "Taken")
            }
            .font(.caption2)

            // Cabin Rows 1...6 (Lab 1: Closed Range Operator)
            ForEach(1...6, id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(columns, id: \.self) { col in
                        let seatCode = "\(row)\(col)"
                        let isTaken = occupiedSeats.contains(seatCode)
                        let isSelected = (selectedSeat == seatCode)

                        if col == "C" {
                            Text("\(row)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .frame(width: 20)
                        }

                        Button {
                            if !isTaken {
                                selectedSeat = seatCode
                            }
                        } label: {
                            Text(seatCode)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    isTaken ? Color.gray.opacity(0.3) :
                                        (isSelected ? Color.blue : Color.blue.opacity(0.12))
                                )
                                .foregroundStyle(
                                    isTaken ? .secondary : (isSelected ? .white : .blue)
                                )
                                .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                        .disabled(isTaken)
                    }
                }
            }
        }
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 12, height: 12)
            Text(label)
                .foregroundStyle(.secondary)
        }
    }
}
