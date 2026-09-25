import Foundation

/// Valeurs proposées dans les steppers pour la prochaine série.
public struct SetSuggestion: Hashable, Sendable {
    public var reps: Int
    public var weight: Double
    public var durationSeconds: Int
    public var rir: Int?

    public init(reps: Int, weight: Double, durationSeconds: Int = 0, rir: Int? = nil) {
        self.reps = reps
        self.weight = weight
        self.durationSeconds = durationSeconds
        self.rir = rir
    }

    public init(_ set: SetSnapshot) {
        self.init(reps: set.reps, weight: set.weight, durationSeconds: Int(set.duration), rir: set.rir)
    }

    /// Valeurs de départ quand l'exercice n'a jamais été réalisé.
    public static func fallback(for tracking: TrackingMode, movement: MovementPattern) -> SetSuggestion {
        switch tracking {
        case .weightReps: return SetSuggestion(reps: 10, weight: 20)
        case .bodyweightReps, .reps: return SetSuggestion(reps: 10, weight: 0)
        case .duration: return SetSuggestion(reps: 0, weight: 0, durationSeconds: movement == .cardio ? 600 : 30)
        case .weightDuration: return SetSuggestion(reps: 0, weight: 20, durationSeconds: 30)
        }
    }
}

public enum SetPrefill {
    /// Règles, par ordre de priorité :
    /// 1. la dernière série déjà faite dans la séance en cours ;
    /// 2. la série de même rang lors de la dernière séance (ou la dernière série si elle en avait moins) ;
    /// 3. une valeur par défaut.
    /// Le RIR suit la même règle (non renseigné par défaut).
    public static func suggestion(
        currentSets: [SetSnapshot],
        lastSessionSets: [SetSnapshot],
        fallback: SetSuggestion
    ) -> SetSuggestion {
        if let last = currentSets.last {
            return SetSuggestion(last)
        }
        if !lastSessionSets.isEmpty {
            let index = min(currentSets.count, lastSessionSets.count - 1)
            return SetSuggestion(lastSessionSets[index])
        }
        return fallback
    }
}
