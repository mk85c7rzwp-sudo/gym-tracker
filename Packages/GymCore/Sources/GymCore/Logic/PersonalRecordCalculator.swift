import Foundation

/// Meilleure valeur d'un type de record et la série qui l'a établie.
public struct RecordBest: Hashable, Sendable {
    public var kind: RecordKind
    public var value: Double
    public var set: SetSnapshot

    public init(kind: RecordKind, value: Double, set: SetSnapshot) {
        self.kind = kind
        self.value = value
        self.set = set
    }
}

public enum PersonalRecordCalculator {
    /// Meilleures valeurs pour chaque type de record. En cas d'égalité, la série la plus ancienne est conservée.
    public static func bests(
        from sets: [SetSnapshot],
        kinds: [RecordKind] = RecordKind.allCases
    ) -> [RecordKind: RecordBest] {
        var result: [RecordKind: RecordBest] = [:]
        let chronological = sets.sorted { $0.date < $1.date }
        for set in chronological {
            for kind in kinds {
                let value = kind.value(for: set)
                guard value > 0 else { continue }
                if let current = result[kind], value <= current.value + 0.0001 { continue }
                result[kind] = RecordBest(kind: kind, value: value, set: set)
            }
        }
        return result
    }

    /// Types de records battus par `candidate` par rapport aux meilleures valeurs précédentes.
    /// Aucun record n'est signalé sans historique préalable (première série sur l'exercice).
    public static func improvedKinds(
        previous: [RecordKind: Double],
        candidate: SetSnapshot,
        kinds: [RecordKind] = RecordKind.allCases
    ) -> [RecordKind] {
        guard !previous.isEmpty else { return [] }
        return kinds.filter { kind in
            let value = kind.value(for: candidate)
            guard value > 0 else { return false }
            guard let old = previous[kind] else { return true }
            return value > old + 0.0001
        }
    }
}
