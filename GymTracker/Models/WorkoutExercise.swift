import Foundation
import SwiftData
import GymCore

/// Un exercice dans une séance (entité de jointure ordonnée).
///
/// Le nom, le muscle principal et le mode de suivi sont figés à l'ajout : une séance archivée
/// n'est jamais modifiée par le renommage, la modification ou la suppression ultérieure de l'exercice.
@Model
final class WorkoutExercise {
    var id: UUID = UUID()
    var order: Int = 0
    var exerciseName: String = ""
    var primaryMuscleRaw: String = MuscleGroup.fullBody.rawValue
    var movementRaw: String = MovementPattern.isolation.rawValue
    var trackingRaw: String = TrackingMode.weightReps.rawValue

    var session: WorkoutSession?
    var exercise: Exercise?

    @Relationship(deleteRule: .cascade, inverse: \ExerciseSet.entry)
    var sets: [ExerciseSet] = []

    /// Les relations (`exercise`, `session`) sont affectées après l'insertion dans le contexte.
    init(snapshotOf exercise: Exercise, order: Int) {
        self.id = UUID()
        self.order = order
        self.exerciseName = exercise.name
        self.primaryMuscleRaw = exercise.primaryMuscleRaw
        self.movementRaw = exercise.movementRaw
        self.trackingRaw = exercise.trackingRaw
    }

    var displayName: String { exerciseName }

    var primaryMuscle: MuscleGroup { MuscleGroup(rawValue: primaryMuscleRaw) ?? .fullBody }

    var movement: MovementPattern { MovementPattern(rawValue: movementRaw) ?? .isolation }

    var tracking: TrackingMode { TrackingMode(rawValue: trackingRaw) ?? .weightReps }

    var orderedSets: [ExerciseSet] {
        sets.filter { !$0.isDeleted }.sorted { $0.order < $1.order }
    }

    var completedSets: [ExerciseSet] {
        orderedSets.filter(\.isCompleted)
    }

    var hasCompletedSets: Bool { sets.contains { $0.isCompleted && !$0.isDeleted } }

    var volume: Double { completedSets.reduce(0) { $0 + $1.volume } }
}
