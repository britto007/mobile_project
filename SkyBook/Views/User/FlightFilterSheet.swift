import SwiftUI

// MARK: - Lab 3: Child Sheet Demonstrating Two-Way @Binding Properties
struct FlightFilterSheet: View {
    @Binding var selectedOrigin: String
    @Binding var maxPrice: Double
    @Binding var directOnly: Bool
    @Binding var sortOption: FlightSortOption

    let availableOrigins: [String]
    let onReset: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Route & Stops")) {
                    Picker("Departure Airport", selection: $selectedOrigin) {
                        ForEach(availableOrigins, id: \.self) { code in
                            Text(code).tag(code)
                        }
                    }

                    Toggle("Direct Flights Only", isOn: $directOnly)
                }

                Section(header: Text("Maximum Base Fare: \(FareHelper.shared.formatCurrency(maxPrice))")) {
                    Slider(value: $maxPrice, in: 50...1500, step: 25)
                }

                Section(header: Text("Sort Results By")) {
                    Picker("Sort By", selection: $sortOption) {
                        ForEach(FlightSortOption.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.inline)
                }

                Section {
                    Button("Reset All Filters", role: .destructive) {
                        onReset()
                    }
                }
            }
            .navigationTitle("Filter Flights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
