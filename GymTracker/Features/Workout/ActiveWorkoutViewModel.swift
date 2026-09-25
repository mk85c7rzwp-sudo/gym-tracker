import Foundation
import Observation
import GymCore

/// Records battus à célébrer à l'écran.
struct RecordCelebration: Identifiable, Equatable {
    let id = UUID()
    let exerciseName: String
    let kinds: [RecordKind]
}

/// ViewModel de la séance en cours (instance unique, détenue par `AppServices`) :
/// séance active, exercice affiché et valeurs des steppers.
@MainActor
@Observable
final class ActiveWorkoutViewModel {
    private(set) var session: WorkoutSession?
    private(set) var draftReps: Int = 10
    private(set) var draftWeight: Double = 20
    private(set) var draftDuration: Int = 30
    private(set) var lastPerformance: LastPerformance?
    private(set) var celebration: RecordCelebration?
    var isPickerPresented = false

    let restTimer: RestTimerController
    private let workouts: WorkoutService
    private let records: PersonalRecordService
    private let notifications: NotificationService
    @ObservationIgnored private var celebrationTask: Task<Void, Never>?

    init(
        workouts: WorkoutService,
        records: PersonalRecordService,
        restTimer: RestTimerController,
        notifications: NotificationService
    ) {
        self.workouts = workouts
        self.records = records
        self.restTimer = restTimer
        self.notifications = notifications
    }

    // MARK: État dérivé

    var isActive: Bool { session != nil }

    var entries: [WorkoutExercise] { session?.orderedEntries ?? [] }

    var currentEntry: WorkoutExercise? {
        let entries = self.entries
        guard let id = session?.currentEntryID else { return entries.last }
        return entries.first { $0.id == id } ?? entries.last
    }

    var tracking: TrackingMode { currentEntry?.tracking ?? .weightReps }

    var hasNextExercise: Bool {
        guard let current = currentEntry, let index = entries.firstIndex(where: { $0.id == current.id }) else { return false }
        return index + 1 < entries.count
    }

    /// Rang (1-based) de la prochaine série à valider sur l'exercice affiché.
    var nextSetNumber: Int {
        (currentEntry?.completedSets.count ?? 0) + 1
    }

    var weightStep: Double {
        currentEntry?.exercise?.weightIncrement ?? WeightIncrement.default
    }

    var durationStep: Int {
        SetValueRules.durationStep(for: currentEntry?.movement ?? .isolation)
    }

    /// Une série sans répétition (ou sans durée) n'a pas de sens.
    var canValidate: Bool {
        guard currentEntry != nil else { return false }
        if tracking.usesReps && draftReps == 0 { return false }
        if tracking.usesDuration && draftDuration == 0 { return false }
        return true
    }

    // MARK: Cycle de vie

    func restore() {
        session = workouts.activeSession()
        restTimer.restore(for: session)
        refreshDraft()
    }

    func startSession() {
        session = workouts.startSession()
        Haptics.success()
        isPickerPresented = true
        Task { await notifications.requestAuthorizationIfNeeded() }
    }

    /// Termine et archive la séance. Retourne `false` si elle était vide (supprimée).
    @discardableResult
    func finishSession() -> Bool {
        guard let session else { return false }
        let exercises = session.entries.compactMap(\.exercise)
        restTimer.cancel()
        let archived = workouts.finishSession(session)
        records.refresh(for: exercises)
        self.session = nil
        lastPerformance = nil
        if archived { Haptics.success() } else { Haptics.warning() }
        return archived
    }

    func discardSession() {
        guard let session else { return }
        restTimer.cancel()
        let exercises = workouts.deleteSession(session)
        records.refresh(for: exercises)
        self.session = nil
        lastPerformance = nil
        Haptics.warning()
    }

    // MARK: Exercices

    func addExercise(_ exercise: Exercise) {
        guard let session else { return }
        workouts.addExercise(exercise, to: session)
        isPickerPresented = false
        refreshDraft()
        Haptics.tap()
    }

    func select(_ entry: WorkoutExercise) {
        guard let session, session.currentEntryID != entry.id else { return }
        session.currentEntryID = entry.id
        workouts.save()
        refreshDraft()
        Haptics.tick()
    }

    /// Passe à l'exercice suivant, ou ouvre le choix d'exercice s'il n'y en a pas.
    func goToNextExercise() {
        guard let current = currentEntry,
              let index = entries.firstIndex(where: { $0.id == current.id }),
              index + 1 < entries.count else {
            isPickerPresented = true
            return
        }
        select(entries[index + 1])
    }

    func removeEntry(_ entry: WorkoutExercise) {
        let exercise = entry.exercise
        workouts.removeEntry(entry)
        if let exercise { records.refresh(for: exercise) }
        refreshDraft()
    }

    func moveEntries(from source: IndexSet, to destination: Int) {
        guard let session else { return }
        workouts.moveEntries(in: session, from: source, to: destination)
    }

    // MARK: Steppers

    func stepReps(_ direction: Int, multiplier: Int = 1) {
        draftReps = SetValueRules.steppingReps(draftReps, by: direction * multiplier)
    }

    func stepWeight(_ direction: Int, multiplier: Int = 1) {
        draftWeight = SetValueRules.steppingWeight(draftWeight, step: weightStep * Double(multiplier), direction: direction)
    }

    func stepDuration(_ direction: Int, multiplier: Int = 1) {
        draftDuration = SetValueRules.steppingDuration(draftDuration, step: durationStep * multiplier, direction: direction)
    }

    // MARK: Séries

    /// Enregistre la série avec les valeurs des steppers et démarre le repos.
    func validateSet() {
        guard let session, let entry = currentEntry, canValidate else { return }
        let mode = entry.tracking
        workouts.completeSet(
            in: entry,
            reps: mode.usesReps ? draftReps : 0,
            weight: mode.usesWeight ? draftWeight : 0,
            durationSeconds: mode.usesDuration ? draftDuration : 0
        )

        var improved: [RecordKind] = []
        if let exercise = entry.exercise {
            improved = records.refresh(for: exercise)
        }
        if improved.isEmpty {
            Haptics.setCompleted()
        } else {
            Haptics.record()
            celebrate(RecordCelebration(exerciseName: entry.displayName, kinds: improved))
        }

        let rest = entry.exercise?.restDuration ?? .default
        restTimer.start(duration: rest.timeInterval, exerciseName: entry.displayName, in: session)
        refreshDraft()
    }

    /// Ajoute une série planifiée avec les valeurs actuelles des steppers.
    func addPlannedSet() {
        guard let entry = currentEntry, canValidate else { return }
        workouts.addPlannedSet(to: entry, reps: draftReps, weight: draftWeight, durationSeconds: draftDuration)
        Haptics.tap()
    }

    func updateSet(_ set: ExerciseSet, reps: Int, weight: Double, durationSeconds: Int) {
        workouts.updateSet(set, reps: reps, weight: weight, durationSeconds: durationSeconds)
        if set.isCompleted, let exercise = set.entry?.exercise {
            records.refresh(for: exercise)
        }
        refreshDraft()
    }

    func deleteSet(_ set: ExerciseSet) {
        let exercise = set.entry?.exercise
        workouts.deleteSet(set)
        if let exercise { records.refresh(for: exercise) }
        Haptics.tap()
        refreshDraft()
    }

    func moveSets(in entry: WorkoutExercise, from source: IndexSet, to destination: Int) {
        workouts.moveSets(in: entry, from: source, to: destination)
        refreshDraft()
    }

    func dismissCelebration() {
        celebrationTask?.cancel()
        celebration = nil
    }

    // MARK: Privé

    /// Recalcule la dernière performance et les valeurs proposées pour la prochaine série.
    private func refreshDraft() {
        guard let entry = currentEntry else {
            lastPerformance = nil
            return
        }
        if let exercise = entry.exercise {
            lastPerformance = workouts.lastPerformance(for: exercise, excluding: session)
        } else {
            lastPerformance = nil
        }
        let suggestion: SetSuggestion
        if let planned = entry.orderedSets.first(where: { !$0.isCompleted }) {
            suggestion = SetSuggestion(reps: planned.reps, weight: planned.weight, durationSeconds: planned.durationSeconds)
        } else {
            suggestion = SetPrefill.suggestion(
                currentSets: entry.completedSets.map(\.snapshot),
                lastSessionSets: lastPerformance?.sets ?? [],
                fallback: .fallback(for: entry.tracking, movement: entry.movement)
            )
        }
        let fallback = SetSuggestion.fallback(for: entry.tracking, movement: entry.movement)
        draftReps = suggestion.reps > 0 ? suggestion.reps : fallback.reps
        draftWeight = suggestion.weight
        draftDuration = suggestion.durationSeconds > 0 ? suggestion.durationSeconds : fallback.durationSeconds
    }

    private func celebrate(_ celebration: RecordCelebration) {
        self.celebration = celebration
        celebrationTask?.cancel()
        celebrationTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3.5))
            guard !Task.isCancelled else { return }
            self?.celebration = nil
        }
    }
}
