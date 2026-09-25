import Foundation
import SwiftData

enum ModelSchema {
    static let models: [any PersistentModel.Type] = [
        MuscleGroup.self,
        Exercise.self,
        WorkoutSession.self,
        WorkoutExercise.self,
        ExerciseSet.self,
        RestTimer.self,
        PersonalRecord.self
    ]

    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(models)
        let configuration = ModelConfiguration("GymTracker", schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
