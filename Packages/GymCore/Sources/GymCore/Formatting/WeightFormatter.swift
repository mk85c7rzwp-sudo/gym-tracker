import Foundation

public enum WeightFormatter {
    /// « 80 », « 82,5 », « 81,25 » (séparateur décimal selon la locale).
    public static func string(_ weight: Double, locale: Locale = .current) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        formatter.usesGroupingSeparator = false
        return formatter.string(from: NSNumber(value: weight)) ?? "\(weight)"
    }

    /// « 80 kg ».
    public static func withUnit(_ weight: Double, locale: Locale = .current) -> String {
        "\(string(weight, locale: locale)) kg"
    }

    /// Volume lisible : « 850 kg », « 8,4 t ».
    public static func volume(_ kilograms: Double, locale: Locale = .current) -> String {
        if kilograms >= 1_000 {
            let formatter = NumberFormatter()
            formatter.locale = locale
            formatter.numberStyle = .decimal
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 1
            let tons = (kilograms / 100).rounded() / 10
            return "\(formatter.string(from: NSNumber(value: tons)) ?? "\(tons)") t"
        }
        return withUnit(kilograms.rounded(), locale: locale)
    }

    /// « 8 × 80 kg ».
    public static func set(reps: Int, weight: Double, locale: Locale = .current) -> String {
        "\(reps) × \(withUnit(weight, locale: locale))"
    }
}
