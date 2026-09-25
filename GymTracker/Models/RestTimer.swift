import Foundation
import SwiftData
import GymCore

/// Chrono de repos persisté : il survit à la fermeture de l'app.
@Model
final class RestTimer {
    var id: UUID = UUID()
    var durationSeconds: Double = 0
    var startedAt: Date = Date()
    var endsAt: Date = Date()
    var pausedRemaining: Double?
    var exerciseName: String = ""
    /// Durée du repos au lancement, sans les ajustements ±15 s (utilisée par « Recommencer »).
    var baseDurationSeconds: Double = 0

    var session: WorkoutSession?

    init(state: RestTimerState, exerciseName: String, baseDuration: TimeInterval) {
        self.id = UUID()
        self.exerciseName = exerciseName
        self.baseDurationSeconds = baseDuration
        apply(state)
    }

    var state: RestTimerState {
        RestTimerState(duration: durationSeconds, startedAt: startedAt, endsAt: endsAt, pausedRemaining: pausedRemaining)
    }

    func apply(_ state: RestTimerState) {
        durationSeconds = state.duration
        startedAt = state.startedAt
        endsAt = state.endsAt
        pausedRemaining = state.pausedRemaining
    }
}
