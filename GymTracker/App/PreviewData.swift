import Foundation
import SwiftData
import GymCore

/// Séances de démonstration pour les aperçus SwiftUI.
@MainActor
enum PreviewData {
    static func populate(services: AppServices) {
        let context = services.container.mainContext
        let exercises = (try? context.fetch(FetchDescriptor<Exercise>())) ?? []
        func exercise(_ id: String) -> Exercise? { exercises.first { $0.builtInID == id } }
        guard let bench = exercise("barbell-bench-press"),
              let dips = exercise("triceps-dips"),
              let plank = exercise("plank") else { return }

        let calendar = Calendar.current
        for weekOffset in (1...4).reversed() {
            guard let start = calendar.date(byAdding: .day, value: -weekOffset * 3, to: .now) else { continue }
            let session = services.workouts.startSession(at: start)
            let benchEntry = services.workouts.addExercise(bench, to: session)
            let base = 75 + Double(4 - weekOffset) * 2.5
            for (reps, rir) in [(8, 3), (8, 2), (7, 1), (6, 0)] {
                services.workouts.completeSet(in: benchEntry, reps: reps, weight: base, rir: rir, at: start)
            }
            let dipsEntry = services.workouts.addExercise(dips, to: session)
            for reps in [12, 10, 9] {
                services.workouts.completeSet(in: dipsEntry, reps: reps, weight: 0, rir: 2, at: start)
            }
            let plankEntry = services.workouts.addExercise(plank, to: session)
            services.workouts.completeSet(in: plankEntry, reps: 0, weight: 0, durationSeconds: 45 + weekOffset * 5, at: start)
            services.workouts.finishSession(session, at: start.addingTimeInterval(3_900))
        }
        services.records.refresh(for: [bench, dips, plank])
    }
}
