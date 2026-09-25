import Foundation

/// Ce que l'on enregistre pour chaque série. Valeurs brutes stables (persistées).
public enum TrackingMode: String, CaseIterable, Codable, Identifiable, Sendable {
    /// Charge et répétitions (développé couché, curl…).
    case weightReps
    /// Répétitions au poids du corps, lest facultatif (tractions, dips…).
    case bodyweightReps
    /// Répétitions seules, sans charge (élastique, TRX, mobilité…).
    case reps
    /// Durée seule (gainage, cardio, étirements).
    case duration
    /// Charge et durée (marche du fermier…).
    case weightDuration

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .weightReps: return "Charge et reps"
        case .bodyweightReps: return "Poids du corps (+ lest)"
        case .reps: return "Reps seules"
        case .duration: return "Durée"
        case .weightDuration: return "Charge et durée"
        }
    }

    public var usesWeight: Bool { self == .weightReps || self == .bodyweightReps || self == .weightDuration }
    public var usesReps: Bool { self == .weightReps || self == .bodyweightReps || self == .reps }
    public var usesDuration: Bool { self == .duration || self == .weightDuration }
    /// La charge est un lest ajouté au poids du corps (0 = sans lest).
    public var weightIsAddedLoad: Bool { self == .bodyweightReps }
}
