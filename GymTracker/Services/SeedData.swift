import Foundation
import SwiftData

/// Groupes musculaires préchargés au premier lancement.
enum SeedData {
    static let muscleGroups: [(name: String, symbol: String)] = [
        ("Pectoraux", "figure.strengthtraining.traditional"),
        ("Dos", "figure.rower"),
        ("Épaules", "figure.arms.open"),
        ("Biceps", "figure.strengthtraining.functional"),
        ("Triceps", "figure.strengthtraining.functional"),
        ("Avant-bras", "hand.raised.fill"),
        ("Trapèzes", "figure.arms.open"),
        ("Abdominaux", "figure.core.training"),
        ("Lombaires", "figure.flexibility"),
        ("Quadriceps", "figure.step.training"),
        ("Ischio-jambiers", "figure.run"),
        ("Fessiers", "figure.cross.training"),
        ("Adducteurs", "figure.walk"),
        ("Mollets", "figure.walk")
    ]

    @MainActor
    static func seedIfNeeded(in context: ModelContext) {
        let count = (try? context.fetchCount(FetchDescriptor<MuscleGroup>())) ?? 0
        guard count == 0 else { return }
        for (index, group) in muscleGroups.enumerated() {
            context.insert(MuscleGroup(name: group.name, symbolName: group.symbol, sortOrder: index))
        }
        try? context.save()
    }
}
