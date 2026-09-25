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
    let screenAwake: ScreenAwakeService
    let activeWorkout: ActiveWorkoutViewModel
    let defaults: UserDefaults
    @ObservationIgnored private var isAppActive = true

    init(container: ModelContainer, defaults: UserDefaults = .standard) {
        self.container = container
        self.defaults = defaults
        let context = container.mainContext
        ExerciseLibrarySeeder.sync(context: context, defaults: defaults)

        let notifications = NotificationService()
        let workouts = WorkoutService(context: context)
        let records = PersonalRecordService(context: context)
        let restTimer = RestTimerController(context: context, notifications: notifications)
        let library = ExerciseLibraryService(context: context)

        self.notifications = notifications
        self.workouts = workouts
        self.records = records
        self.library = library
        self.restTimer = restTimer
        self.screenAwake = ScreenAwakeService()
        self.activeWorkout = ActiveWorkoutViewModel(
            workouts: workouts,
            records: records,
            library: library,
            restTimer: restTimer,
            notifications: notifications,
            defaults: defaults
        )

        activeWorkout.restore()
    }

    func handleScenePhase(_ phase: ScenePhase) {
        isAppActive = phase == .active
        if isAppActive {
            restTimer.handleBecameActive()
        }
        refreshScreenAwake()
    }

    /// À appeler à chaque changement de séance, de réglage ou de cycle de vie.
    func refreshScreenAwake() {
        screenAwake.update(
            sessionActive: activeWorkout.isActive,
            settingEnabled: AppSettings.isKeepScreenAwakeEnabled(defaults),
            appActive: isAppActive
        )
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
