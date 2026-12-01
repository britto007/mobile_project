import SwiftUI

// MARK: - Lab 3 (NavigationStack & @Binding) + States (@StateObject) + JSON Parsing
struct FlightListView: View {
    // States Topic: @StateObject owns the FlightViewModel lifecycle for this screen
    @StateObject private var flightViewModel = FlightViewModel()
    @EnvironmentObject var firestoreManager: FirestoreManager

    // Lab 3: Programmatic NavigationPath for NavigationStack
    @State private var navigationPath = NavigationPath()
    @State private var showingFilters = false

    private var flights: [Flight] {
        flightViewModel.filteredFlights(adminFlights: firestoreManager.adminFlights)
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(spacing: 14) {
                    statusStrip

                    if flightViewModel.isLoading {
                        ProgressView("Loading flights from JSON...")
                            .padding(.top, 50)
                    } else if let error = flightViewModel.errorMessage {
                        errorBox(message: error)
                    } else if flights.isEmpty {
                        emptyBox
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(flights) { flight in
                                // Lab 3: Value-based NavigationLink
                                NavigationLink(value: AppRoute.flightDetail(flight)) {
                                    FlightCardView(flight: flight)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Explore Flights")
            .searchable(text: $flightViewModel.searchText, prompt: "City, airport code, or airline")
            .refreshable {
                flightViewModel.loadJSONFlights()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingFilters = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                            if flightViewModel.activeFilterCount > 0 {
                                Text("\(flightViewModel.activeFilterCount)")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                }
            }
            // Lab 3: Passing @Binding variables into child filter sheet
            .sheet(isPresented: $showingFilters) {
                FlightFilterSheet(
                    selectedOrigin: $flightViewModel.selectedOrigin,
                    maxPrice: $flightViewModel.maxPrice,
                    directOnly: $flightViewModel.directOnly,
                    sortOption: $flightViewModel.sortOption,
                    availableOrigins: flightViewModel.availableOrigins(adminFlights: firestoreManager.adminFlights),
                    onReset: { flightViewModel.resetFilters() }
                )
            }
            // Lab 3: Central NavigationStack Destinations
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .flightDetail(let flight):
                    FlightDetailView(flight: flight)
                case .bookingForm(let flight, let cabin):
                    BookingFormView(
                        flight: flight,
                        cabinClass: cabin,
                        firestoreManager: firestoreManager,
                        navigationPath: $navigationPath
                    )
                case .boardingPass(let booking):
                    BoardingPassView(booking: booking) {
                        // Programmatically pop back to the root Explore Flights screen
                        navigationPath = NavigationPath()
                    }
                }
            }
            .onAppear {
                if flightViewModel.catalogFlights.isEmpty {
                    flightViewModel.loadJSONFlights()
                }
            }
        }
    }

    private var statusStrip: some View {
        HStack {
            Label(flightViewModel.dataSource.rawValue, systemImage: "doc.text.magnifyingglass")
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.blue.opacity(0.12))
                .foregroundStyle(.blue)
                .cornerRadius(8)

            if !firestoreManager.adminFlights.isEmpty {
                Label("+\(firestoreManager.adminFlights.count) Live", systemImage: "flame.fill")
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.orange.opacity(0.12))
                    .foregroundStyle(.orange)
                    .cornerRadius(8)
            }

            Spacer()

            Text("\(flights.count) flights")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func errorBox(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            Text(message)
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Retry") {
                flightViewModel.loadJSONFlights()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.top, 40)
    }

    private var emptyBox: some View {
        VStack(spacing: 12) {
            Image(systemName: "airplane.circle")
                .font(.system(size: 46))
                .foregroundStyle(.secondary)
            Text("No Matching Flights")
                .font(.headline)
            Text("Try clearing your search or adjusting filters.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if flightViewModel.activeFilterCount > 0 {
                Button("Reset Filters") {
                    flightViewModel.resetFilters()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.top, 50)
    }
}

struct FlightListView_Previews: PreviewProvider {
    static var previews: some View {
        FlightListView()
            .environmentObject(AuthViewModel())
            .environmentObject(FirestoreManager())
    }
}
