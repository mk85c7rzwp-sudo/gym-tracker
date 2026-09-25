import Foundation
import SwiftData
import GymCore

/// Données de démonstration pour les aperçus SwiftUI.
@MainActor
enum PreviewData {
    static func populate(services: AppServices) {
        let context = services.container.mainContext
        let muscles = (try? context.fetch(FetchDescriptor<MuscleGroup>(sortBy: [SortDescriptor(\.sortOrder)]))) ?? []
        func muscle(_ name: String) -> MuscleGroup? { muscles.first { $0.name == name } }

        let bench = Exercise(name: "Développé couché", restDuration: .minutes2_30, weightIncrement: 2.5)
        let dips = Exercise(name: "Dips", restDuration: .minutes2, weightIncrement: 2.5)
        let row = Exercise(name: "Rowing barre", restDuration: .minutes2, weightIncrement: 2.5)
        for exercise in [bench, dips, row] { context.insert(exercise) }
        bench.primaryMuscle = muscle("Pectoraux")
        bench.secondaryMuscles = [muscle("Triceps"), muscle("Épaules")].compactMap { $0 }
        dips.primaryMuscle = muscle("Triceps")
        dips.secondaryMuscles = [muscle("Pectoraux")].compactMap { $0 }
        row.primaryMuscle = muscle("Dos")

        let calendar = Calendar.current
        for weekOffset in (1...4).reversed() {
            guard let start = calendar.date(byAdding: .day, value: -weekOffset * 3, to: .now) else { continue }
            let session = services.workouts.startSession(at: start)
            let benchEntry = services.workouts.addExercise(bench, to: session)
            let base = 75 + Double(4 - weekOffset) * 2.5
            for reps in [8, 8, 7, 6] {
                services.workouts.completeSet(in: benchEntry, reps: reps, weight: base, at: start)
            }
            let dipsEntry = services.workouts.addExercise(dips, to: session)
            for reps in [12, 10, 9] {
                services.workouts.completeSet(in: dipsEntry, reps: reps, weight: 10, at: start)
            }
            services.workouts.finishSession(session, at: start.addingTimeInterval(3_900))
        }
        services.records.refresh(for: [bench, dips, row])
    }
}
