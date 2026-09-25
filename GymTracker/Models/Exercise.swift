import Foundation
import SwiftData
import GymCore

@Model
final class Exercise {
    var id: UUID = UUID()
    var name: String = ""
    var notes: String = ""
    var restSeconds: Int = RestDuration.default.rawValue
    var weightIncrement: Double = WeightIncrement.default
    var createdAt: Date = Date()
    var isArchived: Bool = false

    var primaryMuscle: MuscleGroup?
    var secondaryMuscles: [MuscleGroup] = []

    @Relationship(deleteRule: .nullify, inverse: \WorkoutExercise.exercise)
    var entries: [WorkoutExercise] = []

    @Relationship(deleteRule: .cascade, inverse: \PersonalRecord.exercise)
    var personalRecords: [PersonalRecord] = []

    /// Les groupes musculaires sont affectés après l'insertion dans le contexte.
    init(
        name: String,
        restDuration: RestDuration = .default,
        weightIncrement: Double = WeightIncrement.default,
        notes: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.restSeconds = restDuration.rawValue
        self.weightIncrement = weightIncrement
        self.notes = notes
        self.createdAt = Date()
    }

    var restDuration: RestDuration {
        get { RestDuration(rawValue: restSeconds) ?? RestDuration(closestTo: restSeconds) }
        set { restSeconds = newValue.rawValue }
    }

    /// « Pectoraux · Triceps, Épaules ».
    var musclesDescription: String {
        let secondary = secondaryMuscles
            .sorted { $0.sortOrder < $1.sortOrder }
            .map(\.name)
            .joined(separator: ", ")
        switch (primaryMuscle?.name, secondary.isEmpty) {
        case (let primary?, true): return primary
        case (let primary?, false): return "\(primary) · \(secondary)"
        case (nil, false): return secondary
        case (nil, true): return ""
        }
    }

    /// Date de la dernière séance terminée contenant cet exercice.
    var lastPerformedAt: Date? {
        entries
            .compactMap { entry -> Date? in
                guard let session = entry.session, session.endedAt != nil, entry.hasCompletedSets else { return nil }
                return session.startedAt
            }
            .max()
    }

    func record(_ kind: RecordKind) -> PersonalRecord? {
        personalRecords.first { $0.kind == kind }
    }
}
