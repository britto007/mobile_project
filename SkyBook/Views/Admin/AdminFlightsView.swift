import SwiftUI

// MARK: - Admin Flights Management (Firestore CREATE / UPDATE / DELETE Flights)
struct AdminFlightsView: View {
    @EnvironmentObject var firestoreManager: FirestoreManager
    @StateObject private var flightViewModel = FlightViewModel()

    @State private var showingAddSheet = false
    @State private var flightToEdit: Flight? = nil

    private var allFlights: [Flight] {
        flightViewModel.mergedFlights(with: firestoreManager.adminFlights)
            .sorted { $0.flightNumber < $1.flightNumber }
    }

    var body: some View {
        NavigationStack {
            List {
                Section(footer: Text("Tap any flight to update price, seats, or status (On Time / Delayed / Cancelled). Changes sync live to passengers.")) {
                    ForEach(allFlights) { flight in
                        Button {
                            flightToEdit = flight
                        } label: {
                            adminFlightRow(flight)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            if flight.isAdminManaged == true {
                                Button(role: .destructive) {
                                    firestoreManager.deleteFlight(flight)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }

                            Button {
                                flightToEdit = flight
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.blue)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Manage Flights")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddEditFlightView(existingFlight: nil, firestoreManager: firestoreManager)
            }
            .sheet(item: $flightToEdit) { flight in
                AddEditFlightView(existingFlight: flight, firestoreManager: firestoreManager)
            }
            .onAppear {
                if flightViewModel.catalogFlights.isEmpty {
                    flightViewModel.loadJSONFlights(preferLocalOnly: true)
                }
            }
        }
    }

    private func adminFlightRow(_ flight: Flight) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("\(flight.flightNumber) • \(flight.routeCode)")
                    .font(.headline)
                Spacer()
                Text(flight.status.rawValue)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(flight.status.badgeColor.opacity(0.15))
                    .foregroundStyle(flight.status.badgeColor)
                    .cornerRadius(6)
            }

            HStack {
                Text(flight.airline.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(flight.isAdminManaged == true ? "• Live DB" : "• JSON")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(flight.isAdminManaged == true ? .purple : .blue)

                Spacer()

                Text("\(FareHelper.shared.formatCurrency(flight.basePrice)) • \(flight.seatsAvailable) seats")
                    .font(.caption)
                    .fontWeight(.medium)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Admin Add / Edit Flight Form Sheet (@ObservedObject)
struct AddEditFlightView: View {
    let existingFlight: Flight?
    @ObservedObject var firestoreManager: FirestoreManager
    @Environment(\.dismiss) private var dismiss

    @State private var flightNumber: String
    @State private var airlineName: String
    @State private var originCode: String
    @State private var originCity: String
    @State private var destinationCode: String
    @State private var destinationCity: String
    @State private var departureTime: Date
    @State private var durationMinutes: Int
    @State private var basePriceText: String
    @State private var seatsAvailable: Int
    @State private var stops: Int
    @State private var status: FlightStatus

    init(existingFlight: Flight?, firestoreManager: FirestoreManager) {
        self.existingFlight = existingFlight
        self.firestoreManager = firestoreManager

        let f = existingFlight
        _flightNumber = State(initialValue: f?.flightNumber ?? "BG-501")
        _airlineName = State(initialValue: f?.airline.name ?? "Biman Bangladesh")
        _originCode = State(initialValue: f?.origin.code ?? "DAC")
        _originCity = State(initialValue: f?.origin.city ?? "Dhaka")
        _destinationCode = State(initialValue: f?.destination.code ?? "DXB")
        _destinationCity = State(initialValue: f?.destination.city ?? "Dubai")
        _departureTime = State(initialValue: f?.departureTime ?? Date().addingTimeInterval(86400 * 3))
        _durationMinutes = State(initialValue: f?.durationMinutes ?? 180)
        _basePriceText = State(initialValue: String(Int(f?.basePrice ?? 350)))
        _seatsAvailable = State(initialValue: f?.seatsAvailable ?? 20)
        _stops = State(initialValue: f?.stops ?? 0)
        _status = State(initialValue: f?.status ?? .onTime)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Flight Details")) {
                    TextField("Flight Number (e.g., BG-501)", text: $flightNumber)
                        .textInputAutocapitalization(.characters)
                    TextField("Airline Name", text: $airlineName)
                    Picker("Status", selection: $status) {
                        ForEach(FlightStatus.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                }

                Section(header: Text("Route")) {
                    HStack {
                        TextField("From Code (DAC)", text: $originCode)
                            .textInputAutocapitalization(.characters)
                        TextField("Origin City", text: $originCity)
                    }
                    HStack {
                        TextField("To Code (DXB)", text: $destinationCode)
                            .textInputAutocapitalization(.characters)
                        TextField("Destination City", text: $destinationCity)
                    }
                    DatePicker("Departure", selection: $departureTime)
                }

                Section(header: Text("Pricing & Capacity")) {
                    HStack {
                        Text("Base Price (USD)")
                        Spacer()
                        TextField("350", text: $basePriceText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 90)
                    }

                    Stepper("Duration: \(durationMinutes) mins", value: $durationMinutes, in: 30...1200, step: 15)
                    Stepper("Available Seats: \(seatsAvailable)", value: $seatsAvailable, in: 0...150)
                    Picker("Stops", selection: $stops) {
                        Text("Direct (0)").tag(0)
                        Text("1 Stop").tag(1)
                        Text("2 Stops").tag(2)
                    }
                }

                Section {
                    Button(existingFlight == nil ? "Create Flight" : "Save Flight Updates") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .disabled(flightNumber.trimmingCharacters(in: .whitespaces).isEmpty || airlineName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .navigationTitle(existingFlight == nil ? "New Flight" : "Edit Flight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func saveChanges() {
        let parsedPrice = Double(basePriceText) ?? 250.0
        let cleanNumber = flightNumber.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let cleanAirline = airlineName.trimmingCharacters(in: .whitespacesAndNewlines)
        let airlinePrefix = String(cleanNumber.prefix(2))

        let flight = Flight(
            id: existingFlight?.id ?? "ADMIN-\(Int.random(in: 1000...9999))",
            flightNumber: cleanNumber,
            airline: Airline(
                code: airlinePrefix.isEmpty ? "SB" : airlinePrefix,
                name: cleanAirline,
                logoSymbol: existingFlight?.airline.logoSymbol ?? "airplane.circle.fill"
            ),
            origin: Airport(
                code: originCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                city: originCity.trimmingCharacters(in: .whitespacesAndNewlines),
                country: existingFlight?.origin.country ?? "International",
                terminal: existingFlight?.origin.terminal ?? "T1"
            ),
            destination: Airport(
                code: destinationCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
                city: destinationCity.trimmingCharacters(in: .whitespacesAndNewlines),
                country: existingFlight?.destination.country ?? "International",
                terminal: existingFlight?.destination.terminal ?? "T1"
            ),
            departureTime: departureTime,
            arrivalTime: departureTime.addingTimeInterval(Double(durationMinutes * 60)),
            durationMinutes: durationMinutes,
            basePrice: max(20, parsedPrice),
            seatsAvailable: seatsAvailable,
            stops: stops,
            status: status,
            isAdminManaged: true
        )

        firestoreManager.saveFlight(flight)
        dismiss()
    }
}

struct AdminFlightsView_Previews: PreviewProvider {
    static var previews: some View {
        AdminFlightsView()
            .environmentObject(FirestoreManager())
    }
}
