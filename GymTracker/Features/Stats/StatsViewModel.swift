import Foundation
import Observation
import GymCore

/// Données des statistiques d'un exercice.
@MainActor
@Observable
final class StatsViewModel {
    var selectedExerciseID: UUID?
    private(set) var points: [ExerciseProgressPoint] = []

    private let workouts: WorkoutService

    init(workouts: WorkoutService) {
        self.workouts = workouts
    }

    func load(exercises: [Exercise]) {
        if selectedExerciseID == nil || !exercises.contains(where: { $0.id == selectedExerciseID }) {
            // Par défaut : l'exercice réalisé le plus récemment.
            selectedExerciseID = exercises
                .max { ($0.lastPerformedAt ?? .distantPast) < ($1.lastPerformedAt ?? .distantPast) }?.id
        }
        guard let exercise = exercises.first(where: { $0.id == selectedExerciseID }) else {
            points = []
            return
        }
        points = StatsCalculator.progress(for: workouts.history(for: exercise))
    }

    /// Variation de la charge max entre la première et la dernière séance.
    var weightProgress: Double? {
        guard let first = points.first, let last = points.last, points.count > 1 else { return nil }
        return StatsCalculator.percentChange(from: first.maxWeight, to: last.maxWeight)
    }
}
