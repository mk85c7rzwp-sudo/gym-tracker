import Foundation

/// Présentation d'une série selon ce qui est enregistré pour l'exercice.
public enum SetFormatter {
    /// Composants affichés : ["8 reps", "80 kg"], ["12 reps", "PDC"], ["0:45"], ["40 kg", "0:45"].
    public static func components(
        reps: Int,
        weight: Double,
        durationSeconds: Int,
        tracking: TrackingMode,
        locale: Locale = .current
    ) -> [String] {
        var parts: [String] = []
        if tracking.usesReps {
            parts.append("\(reps) reps")
        }
        if tracking.usesWeight {
            parts.append(weightLabel(weight, tracking: tracking, locale: locale))
        }
        if tracking.usesDuration {
            parts.append(DurationFormatter.clock(TimeInterval(durationSeconds)))
        }
        return parts
    }

    /// « 8 reps × 80 kg ».
    public static func summary(_ set: SetSnapshot, tracking: TrackingMode, locale: Locale = .current) -> String {
        components(reps: set.reps, weight: set.weight, durationSeconds: Int(set.duration), tracking: tracking, locale: locale)
            .joined(separator: " × ")
    }

    /// Charge affichée : « 80 kg », ou pour un exercice au poids du corps « PDC » / « +10 kg ».
    public static func weightLabel(_ weight: Double, tracking: TrackingMode, locale: Locale = .current) -> String {
        guard tracking.weightIsAddedLoad else { return WeightFormatter.withUnit(weight, locale: locale) }
        return weight > 0 ? "+\(WeightFormatter.withUnit(weight, locale: locale))" : "PDC"
    }
}
