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
        entries.sorted { $0.order < $1.order }
    }

    var duration: TimeInterval {
        (endedAt ?? Date()).timeIntervalSince(startedAt)
    }

    var completedSets: [ExerciseSet] {
        entries.flatMap(\.completedSets)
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
    var generatedTitle: String {
        let muscles = orderedEntries.flatMap { entry in
            Array(repeating: entry.exercise?.primaryMuscle?.name ?? "", count: entry.completedSets.count)
        }
        return SessionTitleBuilder.title(forMuscles: muscles)
    }
}
