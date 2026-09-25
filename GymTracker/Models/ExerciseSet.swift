import Foundation
import SwiftData
import GymCore

@Model
final class ExerciseSet {
    var id: UUID = UUID()
    var order: Int = 0
    var reps: Int = 0
    /// Charge en kg.
    var weight: Double = 0
    /// `false` : série planifiée (ajoutée mais pas encore réalisée).
    var isCompleted: Bool = false
    var completedAt: Date?

    var entry: WorkoutExercise?

    init(order: Int, reps: Int, weight: Double, isCompleted: Bool, completedAt: Date? = nil) {
        self.id = UUID()
        self.order = order
        self.reps = reps
        self.weight = weight
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }

    var volume: Double { Double(reps) * weight }

    var snapshot: SetSnapshot {
        SetSnapshot(reps: reps, weight: weight, date: completedAt ?? entry?.session?.startedAt ?? Date())
    }
}
