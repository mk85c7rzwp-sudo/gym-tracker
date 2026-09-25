import Foundation

/// Séries d'un exercice lors d'une séance.
public struct ExerciseSessionSets: Hashable, Sendable {
    public var date: Date
    public var sets: [SetSnapshot]

    public init(date: Date, sets: [SetSnapshot]) {
        self.date = date
        self.sets = sets
    }
}

/// Point de progression d'un exercice pour une séance.
public struct ExerciseProgressPoint: Hashable, Identifiable, Sendable {
    public var date: Date
    public var maxWeight: Double
    /// Nombre de répétitions de la meilleure série à la charge maximale.
    public var repsAtMaxWeight: Int
    /// Plus grand nombre de répétitions sur une série.
    public var bestReps: Int
    public var totalReps: Int
    public var estimatedOneRepMax: Double
    public var volume: Double
    /// Plus longue série chronométrée (secondes).
    public var bestDuration: TimeInterval

    public var id: Date { date }
}

/// Résumé chiffré d'une séance.
public struct SessionSummary: Hashable, Sendable {
    public var duration: TimeInterval
    public var exerciseCount: Int
    public var setCount: Int
    public var totalReps: Int
    public var totalVolume: Double

    public init(duration: TimeInterval, exerciseCount: Int, setCount: Int, totalReps: Int, totalVolume: Double) {
        self.duration = duration
        self.exerciseCount = exerciseCount
        self.setCount = setCount
        self.totalReps = totalReps
        self.totalVolume = totalVolume
    }
}

public enum StatsCalculator {
    /// Progression d'un exercice, triée chronologiquement. Les séances sans série valide sont ignorées.
    public static func progress(for sessions: [ExerciseSessionSets]) -> [ExerciseProgressPoint] {
        sessions
            .compactMap { session -> ExerciseProgressPoint? in
                let sets = session.sets.filter { $0.reps > 0 || $0.duration > 0 }
                guard !sets.isEmpty else { return nil }
                let maxWeight = sets.map(\.weight).max() ?? 0
                let repsAtMax = sets.filter { $0.weight == maxWeight }.map(\.reps).max() ?? 0
                return ExerciseProgressPoint(
                    date: session.date,
                    maxWeight: maxWeight,
                    repsAtMaxWeight: repsAtMax,
                    bestReps: sets.map(\.reps).max() ?? 0,
                    totalReps: sets.reduce(0) { $0 + $1.reps },
                    estimatedOneRepMax: sets.map(\.estimatedOneRepMax).max() ?? 0,
                    volume: volume(of: sets),
                    bestDuration: sets.map(\.duration).max() ?? 0
                )
            }
            .sorted { $0.date < $1.date }
    }

    public static func volume(of sets: [SetSnapshot]) -> Double {
        sets.reduce(0) { $0 + $1.volume }
    }

    public static func summary(start: Date, end: Date, exercises: [[SetSnapshot]]) -> SessionSummary {
        let nonEmpty = exercises.filter { !$0.isEmpty }
        let all = nonEmpty.flatMap { $0 }
        return SessionSummary(
            duration: max(0, end.timeIntervalSince(start)),
            exerciseCount: nonEmpty.count,
            setCount: all.count,
            totalReps: all.reduce(0) { $0 + $1.reps },
            totalVolume: volume(of: all)
        )
    }

    /// Variation en pourcentage entre deux valeurs (nil si la référence est nulle).
    public static func percentChange(from old: Double, to new: Double) -> Double? {
        guard old > 0 else { return nil }
        return (new - old) / old * 100
    }
}
