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
    let notifications: NotificationService
    let restTimer: RestTimerController
    let connectivity: PhoneConnectivityService
    let activeWorkout: ActiveWorkoutViewModel

    init(container: ModelContainer) {
        self.container = container
        let context = container.mainContext
        SeedData.seedIfNeeded(in: context)

        let notifications = NotificationService()
        let workouts = WorkoutService(context: context)
        let records = PersonalRecordService(context: context)
        let restTimer = RestTimerController(context: context, notifications: notifications)
        let connectivity = PhoneConnectivityService()

        self.notifications = notifications
        self.workouts = workouts
        self.records = records
        self.restTimer = restTimer
        self.connectivity = connectivity
        self.activeWorkout = ActiveWorkoutViewModel(
            workouts: workouts,
            records: records,
            restTimer: restTimer,
            notifications: notifications,
            connectivity: connectivity
        )

        activeWorkout.restore()
        connectivity.activate()
    }

    func handleScenePhase(_ phase: ScenePhase) {
        if phase == .active {
            restTimer.handleBecameActive()
            connectivity.sendCurrentSnapshot()
        }
    }

    /// Instance pour les aperçus SwiftUI, avec quelques données de démonstration.
    static func preview() -> AppServices {
        // swiftlint:disable:next force_try
        let container = try! ModelSchema.makeContainer(inMemory: true)
        let services = AppServices(container: container)
        PreviewData.populate(services: services)
        return services
    }
}
