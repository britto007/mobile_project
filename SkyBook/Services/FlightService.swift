import Foundation

// MARK: - JSON Parsing Service (URLSession Remote Fetch + Local Bundled Fallback)
enum FlightDataSource: String {
    case remoteAPI = "Remote JSON"
    case localBundle = "Bundled JSON"
}

enum FlightServiceError: LocalizedError {
    case localFileNotFound
    case decodingFailed(String)

    var errorDescription: String? {
        switch self {
        case .localFileNotFound:
            return "Could not find flights.json inside the app bundle."
        case .decodingFailed(let detail):
            return "Failed to parse flight JSON: \(detail)"
        }
    }
}

final class FlightService {
    // Optional remote JSON endpoint (replace with your own GitHub Gist or Mocky URL if desired).
    // If offline or unreachable, the app automatically falls back to bundled `flights.json`.
    static let remoteCatalogURL = URL(string: "https://raw.githubusercontent.com/skybook-demo/catalog/main/flights.json")

    // Lab 2: Lazy Stored Property (created only when first needed)
    lazy var decoder: JSONDecoder = {
        let jsonDecoder = JSONDecoder()
        jsonDecoder.dateDecodingStrategy = .iso8601
        return jsonDecoder
    }()

    private lazy var urlSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 3.0
        config.timeoutIntervalForResource = 5.0
        return URLSession(configuration: config)
    }()

    // Lab 1: Passing a Closure as a Function Argument + Guard Statements
    /// Attempts to fetch JSON from a remote URL via URLSession; falls back to bundled `flights.json`.
    func loadFlights(
        preferLocalOnly: Bool = false,
        completion: @escaping (Result<(flights: [Flight], source: FlightDataSource), Error>) -> Void
    ) {
        if preferLocalOnly {
            deliverBundledFlights(completion: completion)
            return
        }

        guard let url = Self.remoteCatalogURL else {
            deliverBundledFlights(completion: completion)
            return
        }

        urlSession.dataTask(with: url) { [weak self] data, response, error in
            guard let self = self else { return }

            if error == nil,
               let httpResponse = response as? HTTPURLResponse,
               (200...299).contains(httpResponse.statusCode),
               let data = data,
               let catalog = try? self.decoder.decode(FlightCatalog.self, from: data),
               !catalog.flights.isEmpty {
                DispatchQueue.main.async {
                    completion(.success((flights: catalog.flights, source: .remoteAPI)))
                }
                return
            }

            // Automatic fallback to bundled local JSON so the demo always works offline
            self.deliverBundledFlights(completion: completion)
        }.resume()
    }

    private func deliverBundledFlights(
        completion: @escaping (Result<(flights: [Flight], source: FlightDataSource), Error>) -> Void
    ) {
        do {
            let flights = try decodeBundledFlights()
            DispatchQueue.main.async {
                completion(.success((flights: flights, source: .localBundle)))
            }
        } catch {
            DispatchQueue.main.async {
                completion(.failure(error))
            }
        }
    }

    /// Parses `flights.json` directly from the Xcode app bundle using Codable + JSONDecoder.
    func decodeBundledFlights() throws -> [Flight] {
        guard let fileURL = Bundle.main.url(forResource: "flights", withExtension: "json") else {
            throw FlightServiceError.localFileNotFound
        }

        do {
            let data = try Data(contentsOf: fileURL)
            let catalog = try decoder.decode(FlightCatalog.self, from: data)
            return catalog.flights
        } catch {
            throw FlightServiceError.decodingFailed(error.localizedDescription)
        }
    }
}
