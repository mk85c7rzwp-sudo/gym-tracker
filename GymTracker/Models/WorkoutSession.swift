import Foundation
import SwiftData
import GymCore

@Model
final class WorkoutSession {
    var id: UUID = UUID()
    var title: String = ""
    var isTitleCustom: Bool = false
    var startedAt: Date = Date()
    var endedAt: Date?
    var notes: String = ""
    /// Exercice affiché dans la séance en cours.
    var currentEntryID: UUID?

    @Relationship(deleteRule: .cascade, inverse: \WorkoutExercise.session)
    var entries: [WorkoutExercise] = []

    @Relationship(deleteRule: .cascade, inverse: \RestTimer.session)
    var restTimer: RestTimer?

    init(startedAt: Date = Date()) {
        self.id = UUID()
        self.startedAt = startedAt
        self.title = SessionTitleBuilder.defaultTitle
    }

    var isActive: Bool { endedAt == nil }

    var orderedEntries: [WorkoutExercise] {
        entries.filter { !$0.isDeleted }.sorted { $0.order < $1.order }
    }

    var duration: TimeInterval {
        (endedAt ?? Date()).timeIntervalSince(startedAt)
    }

    var completedSets: [ExerciseSet] {
        entries.filter { !$0.isDeleted }.flatMap(\.completedSets)
    }

    var completedSetCount: Int { completedSets.count }

    var totalReps: Int { completedSets.reduce(0) { $0 + $1.reps } }

    var totalVolume: Double { completedSets.reduce(0) { $0 + $1.volume } }

    var summary: SessionSummary {
        StatsCalculator.summary(
            start: startedAt,
            end: endedAt ?? Date(),
            exercises: orderedEntries.map { $0.completedSets.map(\.snapshot) }
        )
    }

    /// Titre calculé à partir des muscles principaux des séries réalisées.
    /// Le cardio et la mobilité ne comptent que si la séance ne contient rien d'autre.
    var generatedTitle: String {
        func muscles(_ entries: [WorkoutExercise]) -> [String] {
            entries.flatMap { Array(repeating: $0.primaryMuscle.name, count: $0.completedSets.count) }
        }
        let strength = orderedEntries.filter { $0.movement.countsTowardSessionTitle }
        let names = muscles(strength)
        return SessionTitleBuilder.title(forMuscles: names.isEmpty ? muscles(orderedEntries) : names)
    }
}
