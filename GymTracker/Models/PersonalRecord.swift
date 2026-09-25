import Foundation
import SwiftData
import GymCore

/// Meilleure performance d'un exercice pour un type de record. Dérivé des séries (recalculé).
@Model
final class PersonalRecord {
    var id: UUID = UUID()
    var kindRaw: String = RecordKind.maxWeight.rawValue
    var value: Double = 0
    var reps: Int = 0
    var weight: Double = 0
    var achievedAt: Date = Date()

    var exercise: Exercise?

    init(best: RecordBest) {
        self.id = UUID()
        update(from: best)
    }

    var kind: RecordKind {
        get { RecordKind(rawValue: kindRaw) ?? .maxWeight }
        set { kindRaw = newValue.rawValue }
    }

    func update(from best: RecordBest) {
        kindRaw = best.kind.rawValue
        value = best.value
        reps = best.set.reps
        weight = best.set.weight
        achievedAt = best.set.date
    }
}
