import Foundation

// MARK: - Lab 1 & Lab 2 Showcase: Tuples, Switch Ranges/Where, Variadic Params, Closures, Lazy Property
final class FareHelper {
    static let shared = FareHelper()

    // Lab 2: Type (static) Properties
    static let extraBaggageFee: Double = 35.0
    static let priorityBoardingFee: Double = 20.0
    static let promoCodeName: String = "SKY10"

    // Lab 2: Lazy Stored Property
    lazy var currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    // Lab 1: Capturing Closure (remembers sequence counter between calls)
    private let nextReferenceCode: () -> String = {
        var sequence = Int.random(in: 1000...8999)
        return {
            sequence += 1
            return "SKY-\(sequence)"
        }
    }()

    func generateBookingReference() -> String {
        nextReferenceCode()
    }

    func formatCurrency(_ amount: Double) -> String {
        // Lab 1: Nil-Coalescing Operator (??)
        currencyFormatter.string(from: NSNumber(value: amount)) ?? "$\(Int(amount))"
    }

    // Lab 1: Variadic Parameter (...) + For-In Loop
    func sumExtraFees(_ fees: Double...) -> Double {
        var total = 0.0
        for fee in fees {
            total += fee
        }
        return total
    }

    // Lab 1: Switch with Tuple & `where` Clause
    func automaticDiscountRate(cabin: CabinClass, passengers: Int) -> Double {
        switch (cabin, passengers) {
        case (_, let count) where count >= 3:
            return 0.08 // 8% group travel discount
        case (.business, _), (.first, _):
            return 0.05 // 5% premium cabin member discount
        default:
            return 0.0
        }
    }

    // Lab 1: Switch with Interval Ranges (..< and ...)
    func haulCategory(durationMinutes: Int) -> String {
        switch durationMinutes {
        case 0..<120:
            return "Short Haul"
        case 120..<360:
            return "Medium Haul"
        default:
            return "Long Haul"
        }
    }

    // Lab 1: Passing a Closure as a Function Argument
    func applyRule(amount: Double, rule: (Double) -> Double) -> Double {
        rule(amount)
    }

    // Lab 1: Default Parameter Value + Tuple Return Type
    func calculateFare(
        flight: Flight,
        cabin: CabinClass,
        passengers: Int,
        promoCode: String? = nil,
        extras: Double = 0
    ) -> (baseFare: Double, tax: Double, discount: Double, total: Double) {
        let baseFare = flight.price(for: cabin, passengers: passengers)

        // Trailing closure to calculate airport tax using Flight.taxRate
        let tax = applyRule(amount: baseFare) { $0 * Flight.taxRate }

        // Combine automatic group/cabin discount with optional SKY10 promo code
        var discountPercent = automaticDiscountRate(cabin: cabin, passengers: passengers)
        if let code = promoCode?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased(),
           code == Self.promoCodeName {
            discountPercent += 0.10
        }

        let discount = (baseFare + tax) * min(discountPercent, 0.25)
        let total = max(0, baseFare + tax + extras - discount)
        return (baseFare: baseFare, tax: tax, discount: discount, total: total)
    }
}
