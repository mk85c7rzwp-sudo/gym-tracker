import Foundation
import Observation
import SwiftData
import GymCore

/// Pilote le chrono de repos : état observable, persistance, notification et vibration de fin.
@MainActor
@Observable
final class RestTimerController {
    private(set) var state: RestTimerState?
    private(set) var exerciseName: String = ""
    /// Vrai quelques secondes après la fin du repos (affichage « C'est reparti »).
    private(set) var justFinished = false

    /// Appelé à chaque changement (synchronisation montre).
    @ObservationIgnored var onChange: (() -> Void)?

    private let context: ModelContext
    private let notifications: NotificationService
    @ObservationIgnored private var session: WorkoutSession?
    @ObservationIgnored private var completionTask: Task<Void, Never>?
    @ObservationIgnored private var finishedFlagTask: Task<Void, Never>?

    init(context: ModelContext, notifications: NotificationService) {
        self.context = context
        self.notifications = notifications
    }

    var isRunning: Bool {
        guard let state else { return false }
        return !state.isFinished()
    }

    // MARK: Actions

    /// Reprend le chrono persisté d'une séance (relance de l'app).
    func restore(for session: WorkoutSession?) {
        self.session = session
        guard let persisted = session?.restTimer else {
            state = nil
            return
        }
        exerciseName = persisted.exerciseName
        let restored = persisted.state
        if restored.isFinished() {
            clear()
        } else {
            state = restored
            scheduleCompletion()
        }
    }

    func start(duration: TimeInterval, exerciseName: String, in session: WorkoutSession) {
        self.session = session
        self.exerciseName = exerciseName
        justFinished = false
        let newState = RestTimerState.started(duration: duration)
        state = newState
        persist(newState)
        scheduleCompletion()
    }

    func add(seconds: TimeInterval) {
        guard let state else { return }
        let updated = state.adding(seconds)
        if updated.isFinished() {
            skip()
            return
        }
        self.state = updated
        persist(updated)
        scheduleCompletion()
        Haptics.tap()
    }

    func togglePause() {
        guard let state else { return }
        let updated = state.isPaused ? state.resumed() : state.paused()
        self.state = updated
        persist(updated)
        scheduleCompletion()
        Haptics.tap()
    }

    func skip() {
        clear()
        Haptics.tap()
    }

    /// Arrêt sans retour haptique (fin de séance).
    func cancel() {
        clear()
        justFinished = false
    }

    /// Retour au premier plan : un repos terminé pendant l'arrière-plan est simplement effacé
    /// (la notification a déjà prévenu l'utilisateur).
    func handleBecameActive() {
        guard let state else { return }
        if state.isFinished() {
            clear()
        } else {
            scheduleCompletion()
        }
    }

    // MARK: Privé

    private func scheduleCompletion() {
        completionTask?.cancel()
        guard let state else { return }
        if state.isPaused {
            notifications.cancelRestEnd()
            onChange?()
            return
        }
        notifications.scheduleRestEnd(at: state.endsAt, exerciseName: exerciseName)
        onChange?()
        let delay = state.remaining()
        completionTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            self?.complete()
        }
    }

    private func complete() {
        guard let state, state.isFinished() else { return }
        Haptics.restFinished()
        clear()
        justFinished = true
        finishedFlagTask?.cancel()
        finishedFlagTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            self?.justFinished = false
        }
    }

    private func clear() {
        completionTask?.cancel()
        completionTask = nil
        notifications.cancelRestEnd()
        state = nil
        if let timer = session?.restTimer {
            session?.restTimer = nil
            context.delete(timer)
            try? context.save()
        }
        onChange?()
    }

    private func persist(_ state: RestTimerState) {
        guard let session else { return }
        if let timer = session.restTimer {
            timer.apply(state)
            timer.exerciseName = exerciseName
        } else {
            let timer = RestTimer(state: state, exerciseName: exerciseName)
            context.insert(timer)
            timer.session = session
        }
        try? context.save()
    }
}
