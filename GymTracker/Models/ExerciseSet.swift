import Foundation
import SwiftData
import GymCore

@Model
final class ExerciseSet {
    var id: UUID = UUID()
    var order: Int = 0
    var reps: Int = 0
    /// Charge en kg (lest pour un exercice au poids du corps).
    var weight: Double = 0
    /// Durée en secondes (exercices chronométrés).
    var durationSeconds: Int = 0
    /// Répétitions en réserve (`nil` = non renseigné).
    var rir: Int?
    /// `false` : série planifiée (ajoutée mais pas encore réalisée).
    var isCompleted: Bool = false
    var completedAt: Date?

    var entry: WorkoutExercise?

    init(order: Int, reps: Int, weight: Double, durationSeconds: Int, rir: Int? = nil, isCompleted: Bool, completedAt: Date? = nil) {
        self.id = UUID()
        self.order = order
        self.reps = reps
        self.weight = weight
        self.durationSeconds = durationSeconds
        self.rir = rir
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }

    var volume: Double { Double(reps) * weight }

    var snapshot: SetSnapshot {
        SetSnapshot(
            reps: reps,
            weight: weight,
            duration: TimeInterval(durationSeconds),
            rir: rir,
            date: completedAt ?? entry?.session?.startedAt ?? Date()
        )
    }

    /// Composants affichés selon le mode de suivi de l'exercice.
    var displayComponents: [String] {
        SetFormatter.components(
            reps: reps,
            weight: weight,
            durationSeconds: durationSeconds,
            rir: rir,
            tracking: entry?.tracking ?? .weightReps
        )
    }
}
