import Foundation

public enum SessionTitleBuilder {
    public static let defaultTitle = "Séance libre"

    /// Construit un titre à partir des groupes musculaires principaux travaillés.
    /// `muscles` : un élément par série réalisée (nom du muscle principal), dans l'ordre de la séance.
    /// Les deux muscles les plus travaillés sont retenus (égalité : ordre d'apparition).
    public static func title(forMuscles muscles: [String], maxComponents: Int = 2) -> String {
        var counts: [String: Int] = [:]
        var firstIndex: [String: Int] = [:]
        for (index, muscle) in muscles.enumerated() where !muscle.isEmpty {
            counts[muscle, default: 0] += 1
            if firstIndex[muscle] == nil { firstIndex[muscle] = index }
        }
        let ranked = counts.keys.sorted { lhs, rhs in
            let lhsCount = counts[lhs, default: 0]
            let rhsCount = counts[rhs, default: 0]
            if lhsCount != rhsCount { return lhsCount > rhsCount }
            return firstIndex[lhs, default: .max] < firstIndex[rhs, default: .max]
        }
        let selected = ranked.prefix(maxComponents)
        guard !selected.isEmpty else { return defaultTitle }
        return selected.joined(separator: " & ")
    }
}
