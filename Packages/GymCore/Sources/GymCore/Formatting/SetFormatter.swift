import Foundation

/// Présentation d'une série selon ce qui est enregistré pour l'exercice.
public enum SetFormatter {
    /// Composants affichés : ["8 reps", "80 kg", "RIR 2"], ["12 reps", "PDC"], ["0:45"], ["40 kg", "0:45"].
    public static func components(
        reps: Int,
        weight: Double,
        durationSeconds: Int,
        rir: Int? = nil,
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
        if tracking.usesReps, let rir {
            parts.append("RIR \(RIR.label(rir))")
        }
        return parts
    }

    /// « 8 reps × 80 kg · RIR 2 ».
    public static func summary(_ set: SetSnapshot, tracking: TrackingMode, locale: Locale = .current) -> String {
        let main = components(reps: set.reps, weight: set.weight, durationSeconds: Int(set.duration), tracking: tracking, locale: locale)
            .joined(separator: " × ")
        guard tracking.usesReps, let rir = set.rir else { return main }
        return "\(main) · RIR \(RIR.label(rir))"
    }

    /// Valeurs affichées sur le bouton de validation : « 80 kg × 8 · RIR 2 », « PDC × 12 », « 0:45 ».
    public static func validationSummary(
        reps: Int,
        weight: Double,
        durationSeconds: Int,
        rir: Int?,
        tracking: TrackingMode,
        locale: Locale = .current
    ) -> String {
        let duration = DurationFormatter.clock(TimeInterval(durationSeconds))
        var text: String
        switch tracking {
        case .weightReps, .bodyweightReps:
            text = "\(weightLabel(weight, tracking: tracking, locale: locale)) × \(reps)"
        case .reps:
            text = "\(reps) reps"
        case .duration:
            text = duration
        case .weightDuration:
            text = "\(weightLabel(weight, tracking: tracking, locale: locale)) × \(duration)"
        }
        if tracking.usesReps, let rir {
            text += " · RIR \(RIR.label(rir))"
        }
        return text
    }

    /// Forme courte pour la colonne « précédent » : « 80 × 8 @2 », « PDC × 12 », « 0:45 ».
    public static func compact(_ set: SetSnapshot, tracking: TrackingMode, locale: Locale = .current) -> String {
        let weight = WeightFormatter.string(set.weight, locale: locale)
        let duration = DurationFormatter.clock(set.duration)
        var text: String
        switch tracking {
        case .weightReps:
            text = "\(weight) × \(set.reps)"
        case .bodyweightReps:
            text = set.weight > 0 ? "+\(weight) × \(set.reps)" : "PDC × \(set.reps)"
        case .reps:
            text = "\(set.reps) reps"
        case .duration:
            text = duration
        case .weightDuration:
            text = "\(weight) × \(duration)"
        }
        if tracking.usesReps, let rir = set.rir {
            text += " @\(RIR.label(rir))"
        }
        return text
    }

    /// Charge affichée : « 80 kg », ou pour un exercice au poids du corps « PDC » / « +10 kg ».
    public static func weightLabel(_ weight: Double, tracking: TrackingMode, locale: Locale = .current) -> String {
        guard tracking.weightIsAddedLoad else { return WeightFormatter.withUnit(weight, locale: locale) }
        return weight > 0 ? "+\(WeightFormatter.withUnit(weight, locale: locale))" : "PDC"
    }
}
