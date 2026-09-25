import Foundation

/// Incréments de charge proposés (kg).
public enum WeightIncrement {
    public static let presets: [Double] = [0.5, 1, 1.25, 2, 2.5, 4, 5]
    public static let `default`: Double = 2.5
}

/// Bornes et opérations des valeurs saisies avec les steppers.
public enum SetValueRules {
    public static let repsRange: ClosedRange<Int> = 0...999
    public static let weightRange: ClosedRange<Double> = 0...1_000
    public static let durationRange: ClosedRange<Int> = 0...(6 * 3_600)

    /// Pas du stepper de durée : la minute pour le cardio, 5 s sinon.
    public static func durationStep(for movement: MovementPattern) -> Int {
        movement == .cardio ? 60 : 5
    }

    /// Incrémente des répétitions et borne le résultat.
    public static func steppingReps(_ reps: Int, by delta: Int) -> Int {
        min(max(reps + delta, repsRange.lowerBound), repsRange.upperBound)
    }

    /// Incrémente une charge d'un pas donné et arrondit au centième pour éviter la dérive des flottants.
    /// Si la charge n'est pas alignée sur le pas, le premier appui l'aligne (ex. 81 kg, pas 2,5 : + → 82,5 ; − → 80).
    public static func steppingWeight(_ weight: Double, step: Double, direction: Int) -> Double {
        guard step > 0, direction != 0 else { return weight }
        let ratio = weight / step
        let aligned = abs(ratio - ratio.rounded()) < 0.0001
        let next: Double
        if aligned {
            next = (ratio.rounded() + Double(direction)) * step
        } else {
            next = (direction > 0 ? ratio.rounded(.up) : ratio.rounded(.down)) * step
        }
        let rounded = (next * 100).rounded() / 100
        return min(max(rounded, weightRange.lowerBound), weightRange.upperBound)
    }

    /// Incrémente une durée (secondes) en l'alignant sur le pas.
    public static func steppingDuration(_ seconds: Int, step: Int, direction: Int) -> Int {
        guard step > 0, direction != 0 else { return seconds }
        let next: Int
        if seconds % step == 0 {
            next = seconds + direction * step
        } else {
            next = direction > 0 ? (seconds / step + 1) * step : (seconds / step) * step
        }
        return min(max(next, durationRange.lowerBound), durationRange.upperBound)
    }
}
