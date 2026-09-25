import Foundation
import Observation
import SwiftData
import GymCore

/// Création / modification d'un exercice.
@MainActor
@Observable
final class ExerciseEditorViewModel {
    var name: String
    var primaryMuscleID: UUID?
    var secondaryMuscleIDs: Set<UUID>
    var restDuration: RestDuration
    var weightIncrement: Double
    var notes: String

    let exercise: Exercise?

    init(exercise: Exercise? = nil, suggestedMuscle: MuscleGroup? = nil) {
        self.exercise = exercise
        self.name = exercise?.name ?? ""
        self.primaryMuscleID = exercise?.primaryMuscle?.id ?? suggestedMuscle?.id
        self.secondaryMuscleIDs = Set(exercise?.secondaryMuscles.map(\.id) ?? [])
        self.restDuration = exercise?.restDuration ?? .default
        self.weightIncrement = exercise?.weightIncrement ?? WeightIncrement.default
        self.notes = exercise?.notes ?? ""
    }

    var isEditing: Bool { exercise != nil }

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var canSave: Bool { !trimmedName.isEmpty && primaryMuscleID != nil }

    func togglePrimary(_ muscle: MuscleGroup) {
        primaryMuscleID = muscle.id
        secondaryMuscleIDs.remove(muscle.id)
    }

    func toggleSecondary(_ muscle: MuscleGroup) {
        guard muscle.id != primaryMuscleID else { return }
        if secondaryMuscleIDs.contains(muscle.id) {
            secondaryMuscleIDs.remove(muscle.id)
        } else {
            secondaryMuscleIDs.insert(muscle.id)
        }
    }

    /// Enregistre et retourne l'exercice (nouveau ou modifié).
    @discardableResult
    func save(in context: ModelContext, muscles: [MuscleGroup]) -> Exercise? {
        guard canSave else { return nil }
        let target: Exercise
        if let exercise {
            target = exercise
        } else {
            target = Exercise(name: trimmedName)
            context.insert(target)
        }
        target.name = trimmedName
        target.restDuration = restDuration
        target.weightIncrement = weightIncrement
        target.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        target.primaryMuscle = muscles.first { $0.id == primaryMuscleID }
        target.secondaryMuscles = muscles
            .filter { secondaryMuscleIDs.contains($0.id) && $0.id != primaryMuscleID }
        try? context.save()
        return target
    }
}
