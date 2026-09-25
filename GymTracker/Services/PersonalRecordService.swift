import Foundation
import SwiftData
import GymCore

/// Maintient les records personnels à partir des séries réalisées.
@MainActor
final class PersonalRecordService {
    let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    /// Recalcule les records d'un exercice et retourne les types dont la valeur a augmenté.
    /// Un exercice sans record préalable n'en signale aucun (première séance).
    @discardableResult
    func refresh(for exercise: Exercise) -> [RecordKind] {
        let snapshots = exercise.entries
            .filter { !$0.isDeleted && $0.session != nil }
            .flatMap { $0.completedSets.filter { !$0.isDeleted }.map(\.snapshot) }
        let kinds = RecordKind.applicable(to: exercise.tracking)
        let bests = PersonalRecordCalculator.bests(from: snapshots, kinds: kinds)
        let hadRecords = exercise.personalRecords.contains { !$0.isDeleted && kinds.contains($0.kind) }
        var improved: [RecordKind] = []

        for kind in RecordKind.allCases {
            let existing = exercise.personalRecords.first { $0.kind == kind && !$0.isDeleted }
            guard let best = bests[kind] else {
                if let existing { context.delete(existing) }
                continue
            }
            if let existing {
                if best.value > existing.value + 0.0001 { improved.append(kind) }
                existing.update(from: best)
            } else {
                let record = PersonalRecord(best: best)
                context.insert(record)
                record.exercise = exercise
                if hadRecords { improved.append(kind) }
            }
        }
        try? context.save()
        return improved
    }

    func refresh(for exercises: [Exercise]) {
        var seen = Set<UUID>()
        for exercise in exercises where seen.insert(exercise.id).inserted {
            refresh(for: exercise)
        }
    }
}
