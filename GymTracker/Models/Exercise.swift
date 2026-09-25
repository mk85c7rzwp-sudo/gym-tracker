import Foundation
import SwiftData
import GymCore

/// Exercice de la bibliothèque : intégré (`builtInID` non nil) ou personnalisé.
@Model
final class Exercise {
    var id: UUID = UUID()
    /// Identifiant stable de la bibliothèque intégrée (`nil` pour un exercice personnalisé).
    var builtInID: String?
    var name: String = ""
    var aliases: [String] = []
    var primaryMuscleRaw: String = MuscleGroup.fullBody.rawValue
    var secondaryMusclesRaw: [String] = []
    var equipmentRaw: String = Equipment.other.rawValue
    var movementRaw: String = MovementPattern.isolation.rawValue
    var trackingRaw: String = TrackingMode.weightReps.rawValue
    var isUnilateral: Bool = false
    var restSeconds: Int = RestDuration.default.rawValue
    var weightIncrement: Double = WeightIncrement.default
    /// Consignes d'exécution (bibliothèque intégrée).
    var instructions: String = ""
    /// Notes personnelles de l'utilisateur.
    var notes: String = ""
    /// Exercice intégré dont l'utilisateur a modifié les valeurs d'origine.
    var isCustomized: Bool = false
    /// Masqué de la bibliothèque et du sélecteur (réversible).
    var isHidden: Bool = false
    /// Exercice personnalisé retiré mais conservé car présent dans l'historique.
    var isArchived: Bool = false
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify, inverse: \WorkoutExercise.exercise)
    var entries: [WorkoutExercise] = []

    @Relationship(deleteRule: .cascade, inverse: \PersonalRecord.exercise)
    var personalRecords: [PersonalRecord] = []

    /// Exercice personnalisé.
    init(
        name: String,
        primaryMuscle: MuscleGroup,
        secondaryMuscles: [MuscleGroup] = [],
        equipment: Equipment,
        movement: MovementPattern,
        tracking: TrackingMode,
        isUnilateral: Bool = false,
        restDuration: RestDuration = .default,
        weightIncrement: Double = WeightIncrement.default,
        notes: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.primaryMuscleRaw = primaryMuscle.rawValue
        self.secondaryMusclesRaw = secondaryMuscles.map(\.rawValue)
        self.equipmentRaw = equipment.rawValue
        self.movementRaw = movement.rawValue
        self.trackingRaw = tracking.rawValue
        self.isUnilateral = isUnilateral
        self.restSeconds = restDuration.rawValue
        self.weightIncrement = weightIncrement
        self.notes = notes
        self.createdAt = Date()
    }

    /// Exercice intégré, créé à partir de la bibliothèque.
    static func builtIn(_ definition: ExerciseDefinition) -> Exercise {
        let exercise = Exercise(
            name: definition.name,
            primaryMuscle: definition.primaryMuscle,
            equipment: definition.equipment,
            movement: definition.movement,
            tracking: definition.tracking
        )
        exercise.builtInID = definition.id
        exercise.apply(definition)
        return exercise
    }

    // MARK: Valeurs typées

    var primaryMuscle: MuscleGroup {
        get { MuscleGroup(rawValue: primaryMuscleRaw) ?? .fullBody }
        set { primaryMuscleRaw = newValue.rawValue }
    }

    var secondaryMuscles: [MuscleGroup] {
        get { secondaryMusclesRaw.compactMap(MuscleGroup.init(rawValue:)) }
        set { secondaryMusclesRaw = newValue.map(\.rawValue) }
    }

    var equipment: Equipment {
        get { Equipment(rawValue: equipmentRaw) ?? .other }
        set { equipmentRaw = newValue.rawValue }
    }

    var movement: MovementPattern {
        get { MovementPattern(rawValue: movementRaw) ?? .isolation }
        set { movementRaw = newValue.rawValue }
    }

    var tracking: TrackingMode {
        get { TrackingMode(rawValue: trackingRaw) ?? .weightReps }
        set { trackingRaw = newValue.rawValue }
    }

    var restDuration: RestDuration {
        get { RestDuration(rawValue: restSeconds) ?? RestDuration(closestTo: restSeconds) }
        set { restSeconds = newValue.rawValue }
    }

    // MARK: Bibliothèque

    var isBuiltIn: Bool { builtInID != nil }

    /// Définition d'origine (exercice intégré).
    var definition: ExerciseDefinition? {
        builtInID.flatMap(ExerciseCatalog.definition(id:))
    }

    /// Applique les valeurs d'une définition. Les notes et les états (masqué, archivé) ne sont pas touchés.
    func apply(_ definition: ExerciseDefinition) {
        name = definition.name
        aliases = definition.aliases
        primaryMuscle = definition.primaryMuscle
        secondaryMuscles = definition.secondaryMuscles
        equipment = definition.equipment
        movement = definition.movement
        tracking = definition.tracking
        isUnilateral = definition.isUnilateral
        restDuration = definition.restDuration
        weightIncrement = definition.weightIncrement
        instructions = definition.instructions
    }

    /// Vrai si les valeurs actuelles sont identiques à la définition d'origine.
    func matches(_ definition: ExerciseDefinition) -> Bool {
        name == definition.name
            && primaryMuscle == definition.primaryMuscle
            && Set(secondaryMuscles) == Set(definition.secondaryMuscles)
            && equipment == definition.equipment
            && movement == definition.movement
            && tracking == definition.tracking
            && isUnilateral == definition.isUnilateral
            && restDuration == definition.restDuration
            && weightIncrement == definition.weightIncrement
    }

    // MARK: Affichage et usage

    /// « Pectoraux · Triceps, Épaules ».
    var musclesDescription: String {
        let secondary = secondaryMuscles
            .sorted { $0.sortOrder < $1.sortOrder }
            .map(\.name)
            .joined(separator: ", ")
        return secondary.isEmpty ? primaryMuscle.name : "\(primaryMuscle.name) · \(secondary)"
    }

    /// Présent dans au moins une séance (en cours ou archivée).
    var isUsed: Bool {
        entries.contains { !$0.isDeleted }
    }

    /// Visible dans la bibliothèque et le sélecteur.
    var isAvailable: Bool { !isHidden && !isArchived }

    /// Pas du stepper de durée (secondes).
    var durationStep: Int { SetValueRules.durationStep(for: movement) }

    func matchesSearch(_ query: String) -> Bool {
        ExerciseSearch.matches(query: query, name: name, aliases: aliases)
    }

    /// Date de la dernière séance terminée contenant cet exercice.
    var lastPerformedAt: Date? {
        entries
            .compactMap { entry -> Date? in
                guard let session = entry.session, session.endedAt != nil, entry.hasCompletedSets else { return nil }
                return session.startedAt
            }
            .max()
    }

    func record(_ kind: RecordKind) -> PersonalRecord? {
        personalRecords.first { $0.kind == kind && !$0.isDeleted }
    }
}
