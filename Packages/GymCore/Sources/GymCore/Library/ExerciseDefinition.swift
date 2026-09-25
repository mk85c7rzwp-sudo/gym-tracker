import Foundation

/// Définition d'un exercice intégré à la bibliothèque. Immuable ; `id` est stable entre les versions.
public struct ExerciseDefinition: Hashable, Identifiable, Sendable {
    public let id: String
    public let name: String
    /// Noms anglais et variantes courantes, utilisés par la recherche.
    public let aliases: [String]
    public let primaryMuscle: MuscleGroup
    public let secondaryMuscles: [MuscleGroup]
    public let equipment: Equipment
    public let movement: MovementPattern
    public let tracking: TrackingMode
    public let isUnilateral: Bool
    public let restDuration: RestDuration
    public let weightIncrement: Double
    public let instructions: String

    public init(
        id: String,
        name: String,
        aliases: [String] = [],
        primaryMuscle: MuscleGroup,
        secondaryMuscles: [MuscleGroup] = [],
        equipment: Equipment,
        movement: MovementPattern,
        tracking: TrackingMode? = nil,
        isUnilateral: Bool = false,
        restDuration: RestDuration? = nil,
        weightIncrement: Double? = nil,
        instructions: String = ""
    ) {
        self.id = id
        self.name = name
        self.aliases = aliases
        self.primaryMuscle = primaryMuscle
        self.secondaryMuscles = secondaryMuscles.filter { $0 != primaryMuscle }
        self.equipment = equipment
        self.movement = movement
        self.tracking = tracking ?? Self.defaultTracking(equipment: equipment, movement: movement)
        self.isUnilateral = isUnilateral
        self.restDuration = restDuration ?? movement.defaultRest(for: equipment)
        self.weightIncrement = weightIncrement ?? equipment.defaultWeightIncrement
        self.instructions = instructions
    }

    /// Suivi par défaut : durée pour le cardio et la mobilité, reps sans charge pour élastique / TRX,
    /// poids du corps (+ lest) pour les exercices sans matériel de charge.
    public static func defaultTracking(equipment: Equipment, movement: MovementPattern) -> TrackingMode {
        if movement == .cardio || movement == .mobility { return .duration }
        switch equipment {
        case .band, .suspension: return .reps
        case .bodyweight, .pullUpBar, .bench: return .bodyweightReps
        case .cardioMachine: return .duration
        default: return .weightReps
        }
    }
}
