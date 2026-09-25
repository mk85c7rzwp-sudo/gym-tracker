import Foundation
import SwiftData

@Model
final class MuscleGroup {
    var id: UUID = UUID()
    var name: String = ""
    var symbolName: String = "figure.strengthtraining.traditional"
    var sortOrder: Int = 0

    @Relationship(deleteRule: .nullify, inverse: \Exercise.primaryMuscle)
    var primaryExercises: [Exercise] = []

    @Relationship(deleteRule: .nullify, inverse: \Exercise.secondaryMuscles)
    var secondaryExercises: [Exercise] = []

    init(name: String, symbolName: String = "figure.strengthtraining.traditional", sortOrder: Int = 0) {
        self.id = UUID()
        self.name = name
        self.symbolName = symbolName
        self.sortOrder = sortOrder
    }
}
