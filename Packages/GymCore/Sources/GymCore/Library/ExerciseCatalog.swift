import Foundation

/// Bibliothèque d'exercices intégrée à l'application.
///
/// Règles d'évolution :
/// - un `id` publié ne change jamais et n'est jamais réutilisé ;
/// - ajouter ou modifier des exercices ⇒ incrémenter `version` ;
/// - ne jamais retirer une définition publiée (des séances peuvent y faire référence).
public enum ExerciseCatalog {
    public static let version = 1

    public static let all: [ExerciseDefinition] =
        chest + back + shoulders + traps + neck + biceps + triceps + forearms
        + abs + lowerBack + quads + hamstrings + glutes + adductors + abductors + calves
        + fullBody + cardio + mobility

    private static let byID: [String: ExerciseDefinition] = Dictionary(
        all.map { ($0.id, $0) },
        uniquingKeysWith: { first, _ in first }
    )

    public static func definition(id: String) -> ExerciseDefinition? {
        byID[id]
    }

    /// Raccourci de déclaration.
    static func e(
        _ id: String,
        _ name: String,
        _ primary: MuscleGroup,
        _ secondary: [MuscleGroup] = [],
        _ equipment: Equipment,
        _ movement: MovementPattern,
        tracking: TrackingMode? = nil,
        uni: Bool = false,
        rest: RestDuration? = nil,
        inc: Double? = nil,
        aka: [String] = [],
        cue: String = ""
    ) -> ExerciseDefinition {
        ExerciseDefinition(
            id: id,
            name: name,
            aliases: aka,
            primaryMuscle: primary,
            secondaryMuscles: secondary,
            equipment: equipment,
            movement: movement,
            tracking: tracking,
            isUnilateral: uni,
            restDuration: rest,
            weightIncrement: inc,
            instructions: cue
        )
    }
}
