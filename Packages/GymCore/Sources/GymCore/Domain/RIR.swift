import Foundation

/// Répétitions en réserve (Reps In Reserve), saisies par pastilles 0…5 (« 5+ »).
public enum RIR {
    public static let values: [Int] = Array(0...5)
    public static let maximum = 5

    /// « 0 » … « 4 », « 5+ ».
    public static func label(_ value: Int) -> String {
        value >= maximum ? "\(maximum)+" : "\(max(0, value))"
    }

    /// Borne une valeur (nil reste nil : non renseigné).
    public static func clamped(_ value: Int?) -> Int? {
        value.map { min(max($0, 0), maximum) }
    }

    /// Le RIR n'a de sens que pour des séries en répétitions, hors cardio et mobilité.
    public static func isApplicable(tracking: TrackingMode, movement: MovementPattern) -> Bool {
        tracking.usesReps && movement != .cardio && movement != .mobility
    }

    /// Sélection par pastille : toucher la valeur déjà choisie revient à « non renseigné ».
    public static func toggled(current: Int?, tapped: Int) -> Int? {
        current == tapped ? nil : clamped(tapped)
    }
}
