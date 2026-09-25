import Foundation
import Observation
import SwiftData
import GymCore

/// Création / modification d'un exercice.
@MainActor
@Observable
final class ExerciseEditorViewModel {
    var name: String
    var notes: String
    var isUnilateral: Bool
    private(set) var primaryMuscle: MuscleGroup?
    private(set) var secondaryMuscles: Set<MuscleGroup>
    private(set) var equipment: Equipment?
    private(set) var movement: MovementPattern?
    private(set) var tracking: TrackingMode
    private(set) var restDuration: RestDuration
    private(set) var weightIncrement: Double

    let exercise: Exercise?

    // Tant que l'utilisateur ne les a pas choisis lui-même, repos, incrément et suivi
    // suivent l'équipement et la catégorie sélectionnés.
    @ObservationIgnored private var restTouched: Bool
    @ObservationIgnored private var incrementTouched: Bool
    @ObservationIgnored private var trackingTouched: Bool

    init(exercise: Exercise? = nil, suggestedMuscle: MuscleGroup? = nil) {
        let isEditing = exercise != nil
        self.exercise = exercise
        self.name = exercise?.name ?? ""
        self.notes = exercise?.notes ?? ""
        self.isUnilateral = exercise?.isUnilateral ?? false
        self.primaryMuscle = exercise?.primaryMuscle ?? suggestedMuscle
        self.secondaryMuscles = Set(exercise?.secondaryMuscles ?? [])
        self.equipment = exercise?.equipment
        self.movement = exercise?.movement
        self.tracking = exercise?.tracking ?? .weightReps
        self.restDuration = exercise?.restDuration ?? .default
        self.weightIncrement = exercise?.weightIncrement ?? WeightIncrement.default
        self.restTouched = isEditing
        self.incrementTouched = isEditing
        self.trackingTouched = isEditing
    }

    var isEditing: Bool { exercise != nil }
    var isBuiltIn: Bool { exercise?.isBuiltIn ?? false }

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var canSave: Bool {
        !trimmedName.isEmpty && primaryMuscle != nil && equipment != nil && movement != nil
    }

    // MARK: Sélections

    func selectPrimary(_ muscle: MuscleGroup) {
        primaryMuscle = muscle
        secondaryMuscles.remove(muscle)
    }

    func toggleSecondary(_ muscle: MuscleGroup) {
        guard muscle != primaryMuscle else { return }
        if secondaryMuscles.contains(muscle) {
            secondaryMuscles.remove(muscle)
        } else {
            secondaryMuscles.insert(muscle)
        }
    }

    func selectEquipment(_ equipment: Equipment) {
        self.equipment = equipment
        applySmartDefaults()
    }

    func selectMovement(_ movement: MovementPattern) {
        self.movement = movement
        applySmartDefaults()
    }

    func selectTracking(_ tracking: TrackingMode) {
        self.tracking = tracking
        trackingTouched = true
    }

    func selectRest(_ rest: RestDuration) {
        restDuration = rest
        restTouched = true
    }

    func selectIncrement(_ increment: Double) {
        weightIncrement = increment
        incrementTouched = true
    }

    // MARK: Enregistrement

    /// Enregistre et retourne l'exercice (nouveau ou modifié).
    @discardableResult
    func save(in context: ModelContext, library: ExerciseLibraryService) -> Exercise? {
        guard canSave, let primaryMuscle, let equipment, let movement else { return nil }
        let target: Exercise
        if let exercise {
            target = exercise
        } else {
            target = Exercise(name: trimmedName, primaryMuscle: primaryMuscle, equipment: equipment, movement: movement, tracking: tracking)
            context.insert(target)
        }
        target.name = trimmedName
        target.primaryMuscle = primaryMuscle
        target.secondaryMuscles = MuscleGroup.allCases.filter { secondaryMuscles.contains($0) && $0 != primaryMuscle }
        target.equipment = equipment
        target.movement = movement
        target.tracking = tracking
        target.isUnilateral = isUnilateral
        target.restDuration = restDuration
        target.weightIncrement = weightIncrement
        target.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        library.updateCustomizationFlag(target)
        library.save()
        return target
    }

    private func applySmartDefaults() {
        if let equipment, !incrementTouched {
            weightIncrement = equipment.defaultWeightIncrement
        }
        guard let equipment, let movement else { return }
        if !restTouched {
            restDuration = movement.defaultRest(for: equipment)
        }
        if !trackingTouched {
            tracking = ExerciseDefinition.defaultTracking(equipment: equipment, movement: movement)
        }
    }
}
