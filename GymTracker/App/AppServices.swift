import Foundation
import Observation
import SwiftData
import SwiftUI

/// Conteneur des dépendances de l'application, injecté via l'environnement SwiftUI.
@MainActor
@Observable
final class AppServices {
    let container: ModelContainer
    let workouts: WorkoutService
    let records: PersonalRecordService
    let library: ExerciseLibraryService
    let notifications: NotificationService
    let restTimer: RestTimerController
    let activeWorkout: ActiveWorkoutViewModel

    init(container: ModelContainer, defaults: UserDefaults = .standard) {
        self.container = container
        let context = container.mainContext
        ExerciseLibrarySeeder.sync(context: context, defaults: defaults)

        let notifications = NotificationService()
        let workouts = WorkoutService(context: context)
        let records = PersonalRecordService(context: context)
        let restTimer = RestTimerController(context: context, notifications: notifications)

        self.notifications = notifications
        self.workouts = workouts
        self.records = records
        self.library = ExerciseLibraryService(context: context)
        self.restTimer = restTimer
        self.activeWorkout = ActiveWorkoutViewModel(
            workouts: workouts,
            records: records,
            restTimer: restTimer,
            notifications: notifications
        )

        activeWorkout.restore()
    }

    func handleScenePhase(_ phase: ScenePhase) {
        if phase == .active {
            restTimer.handleBecameActive()
        }
    }

    /// Instance pour les aperçus SwiftUI, avec quelques séances de démonstration.
    static func preview() -> AppServices {
        let container: ModelContainer
        do {
            container = try ModelSchema.makeContainer(inMemory: true)
        } catch {
            fatalError("Aperçu : stockage en mémoire indisponible : \(error)")
        }
        let defaults = UserDefaults(suiteName: "preview") ?? .standard
        defaults.removeObject(forKey: ExerciseLibrarySeeder.versionKey)
        let services = AppServices(container: container, defaults: defaults)
        PreviewData.populate(services: services)
        return services
    }
}
