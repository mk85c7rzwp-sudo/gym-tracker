import Foundation

/// Valeurs proposées dans les steppers pour la prochaine série.
public struct SetSuggestion: Hashable, Sendable {
    public var reps: Int
    public var weight: Double

    public init(reps: Int, weight: Double) {
        self.reps = reps
        self.weight = weight
    }

    public static let fallback = SetSuggestion(reps: 10, weight: 20)
}

public enum SetPrefill {
    /// Règles, par ordre de priorité :
    /// 1. la dernière série déjà faite dans la séance en cours ;
    /// 2. la série de même rang lors de la dernière séance (ou la dernière série si elle en avait moins) ;
    /// 3. une valeur par défaut.
    public static func suggestion(
        currentSets: [SetSnapshot],
        lastSessionSets: [SetSnapshot],
        fallback: SetSuggestion = .fallback
    ) -> SetSuggestion {
        if let last = currentSets.last {
            return SetSuggestion(reps: last.reps, weight: last.weight)
        }
        if !lastSessionSets.isEmpty {
            let index = min(currentSets.count, lastSessionSets.count - 1)
            let reference = lastSessionSets[index]
            return SetSuggestion(reps: reference.reps, weight: reference.weight)
        }
        return fallback
    }
}
