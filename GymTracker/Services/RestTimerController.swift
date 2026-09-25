import Foundation
import Observation
import SwiftData
import GymCore

/// Pilote le chrono de repos : état observable, persistance, notification et vibration de fin.
///
/// Le chrono ne démarre jamais seul : uniquement via `start(...)` (action « Démarrer le repos »).
/// À la fin, il passe en dépassement (« +0:42 ») jusqu'à `stop()`, `restart()` ou un nouveau `start(...)`.
@MainActor
@Observable
final class RestTimerController {
    enum Phase: Equatable {
        case running
        case paused
        case overtime
    }

    /// Au-delà, un dépassement retrouvé au retour dans l'app est effacé.
    static let maximumOvertime: TimeInterval = 30 * 60

    private(set) var state: RestTimerState?
    private(set) var exerciseName: String = ""
    /// Durée du repos au lancement, sans les ajustements ±15 s.
    private(set) var baseDuration: TimeInterval = 0

    @ObservationIgnored private let context: ModelContext
    @ObservationIgnored private let notifications: NotificationService
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var session: WorkoutSession?
    @ObservationIgnored private var completionTask: Task<Void, Never>?

    init(context: ModelContext, notifications: NotificationService, now: @escaping () -> Date = Date.init) {
        self.context = context
        self.notifications = notifications
        self.now = now
    }

    /// Un chrono est affiché (en cours, en pause ou en dépassement).
    var isVisible: Bool { state != nil }

    func phase(at date: Date) -> Phase? {
        guard let state else { return nil }
        if state.isPaused { return .paused }
        return state.isFinished(at: date) ? .overtime : .running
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
        baseDuration = persisted.baseDurationSeconds > 0 ? persisted.baseDurationSeconds : persisted.durationSeconds
        state = persisted.state
        discardStaleOvertime()
        scheduleCompletion()
    }

    /// Démarre un repos (action explicite de l'utilisateur).
    func start(duration: TimeInterval, exerciseName: String, in session: WorkoutSession) {
        self.session = session
        self.exerciseName = exerciseName
        baseDuration = duration
        let newState = RestTimerState.started(duration: duration, at: now())
        state = newState
        persist(newState)
        scheduleCompletion()
        Haptics.tap()
    }

    /// Recommence depuis la durée initiale du repos lancé (sans les ±15 s).
    func restart() {
        guard let session, baseDuration > 0 else { return }
        start(duration: baseDuration, exerciseName: exerciseName, in: session)
    }

    /// Ajustement temporaire du repos en cours. Ne modifie jamais la durée enregistrée sur l'exercice.
    func add(seconds: TimeInterval) {
        guard let state, !state.isFinished(at: now()) || state.isPaused else { return }
        let updated = state.adding(seconds, at: now())
        self.state = updated
        persist(updated)
        scheduleCompletion()
        Haptics.tap()
    }

    func togglePause() {
        guard let state, state.isPaused || !state.isFinished(at: now()) else { return }
        let updated = state.isPaused ? state.resumed(at: now()) : state.paused(at: now())
        self.state = updated
        persist(updated)
        scheduleCompletion()
        Haptics.tap()
    }

    /// Arrête le repos, ou ferme le bandeau de dépassement.
    func stop() {
        clear()
        Haptics.tap()
    }

    /// Arrêt sans retour haptique (validation d'une série, fin de séance).
    func cancel() {
        clear()
    }

    /// Retour au premier plan : reprogramme la fin, ou efface un dépassement trop ancien.
    func handleBecameActive() {
        discardStaleOvertime()
        scheduleCompletion()
    }

    // MARK: Privé

    private func discardStaleOvertime() {
        guard let state, state.overtime(at: now()) > Self.maximumOvertime else { return }
        clear()
    }

    private func scheduleCompletion() {
        completionTask?.cancel()
        guard let state, !state.isPaused, !state.isFinished(at: now()) else {
            notifications.cancelRestEnd()
            return
        }
        notifications.scheduleRestEnd(at: state.endsAt, exerciseName: exerciseName)
        let delay = state.remaining(at: now())
        completionTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            self?.complete()
        }
    }

    /// Fin du repos au premier plan : vibration, puis dépassement (l'état est conservé).
    private func complete() {
        guard let state, state.isFinished(at: now()), !state.isPaused else { return }
        Haptics.restFinished()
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
    }

    private func persist(_ state: RestTimerState) {
        guard let session else { return }
        if let timer = session.restTimer {
            timer.apply(state)
            timer.exerciseName = exerciseName
            timer.baseDurationSeconds = baseDuration
        } else {
            let timer = RestTimer(state: state, exerciseName: exerciseName, baseDuration: baseDuration)
            context.insert(timer)
            timer.session = session
        }
        try? context.save()
    }
}
