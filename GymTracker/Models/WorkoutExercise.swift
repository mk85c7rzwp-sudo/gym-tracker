import Foundation
import SwiftData
import GymCore

/// Un exercice dans une séance (entité de jointure ordonnée).
@Model
final class WorkoutExercise {
    var id: UUID = UUID()
    var order: Int = 0
    /// Instantané du nom : l'historique reste lisible si l'exercice est renommé ou archivé.
    var exerciseName: String = ""

    var session: WorkoutSession?
    var exercise: Exercise?

    @Relationship(deleteRule: .cascade, inverse: \ExerciseSet.entry)
    var sets: [ExerciseSet] = []

    /// Les relations (`exercise`, `session`) sont affectées après l'insertion dans le contexte.
    init(exerciseName: String, order: Int) {
        self.id = UUID()
        self.exerciseName = exerciseName
        self.order = order
    }

    var displayName: String { exercise?.name ?? exerciseName }

    var orderedSets: [ExerciseSet] {
        sets.sorted { $0.order < $1.order }
    }

    var completedSets: [ExerciseSet] {
        orderedSets.filter(\.isCompleted)
    }

    var hasCompletedSets: Bool { sets.contains(where: \.isCompleted) }

    var volume: Double { completedSets.reduce(0) { $0 + $1.volume } }
}
