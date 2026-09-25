import Foundation
import Observation
import GymCore

/// Records battus à célébrer à l'écran.
struct RecordCelebration: Identifiable, Equatable {
    let id = UUID()
    let exerciseName: String
    let kinds: [RecordKind]
}

/// ViewModel de la séance en cours. Instance unique (partagée avec la montre) :
/// il détient la séance active, l'exercice affiché et les valeurs des steppers.
@MainActor
@Observable
final class ActiveWorkoutViewModel {
    private(set) var session: WorkoutSession?
    private(set) var draftReps: Int = SetSuggestion.fallback.reps
    private(set) var draftWeight: Double = SetSuggestion.fallback.weight
    private(set) var lastPerformance: LastPerformance?
    private(set) var celebration: RecordCelebration?
    var isPickerPresented = false

    private let workouts: WorkoutService
    private let records: PersonalRecordService
    private let notifications: NotificationService
    private let connectivity: PhoneConnectivityService
    let restTimer: RestTimerController
    @ObservationIgnored private var celebrationTask: Task<Void, Never>?

    init(
        workouts: WorkoutService,
        records: PersonalRecordService,
        restTimer: RestTimerController,
        notifications: NotificationService,
        connectivity: PhoneConnectivityService
    ) {
        self.workouts = workouts
        self.records = records
        self.restTimer = restTimer
        self.notifications = notifications
        self.connectivity = connectivity

        connectivity.snapshotProvider = { [weak self] in self?.watchSnapshot() ?? .idle }
        connectivity.commandHandler = { [weak self] command in self?.handle(command) }
        restTimer.onChange = { [weak self] in self?.publishToWatch() }
    }

    // MARK: État dérivé

    var isActive: Bool { session != nil }

    var entries: [WorkoutExercise] { session?.orderedEntries ?? [] }

    var currentEntry: WorkoutExercise? {
        let entries = self.entries
        guard let id = session?.currentEntryID else { return entries.last }
        return entries.first { $0.id == id } ?? entries.last
    }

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
        publishToWatch()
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
        archived ? Haptics.success() : Haptics.warning()
        publishToWatch()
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
        publishToWatch()
    }

    // MARK: Exercices

    func addExercise(_ exercise: Exercise) {
        guard let session else { return }
        workouts.addExercise(exercise, to: session)
        isPickerPresented = false
        refreshDraft()
        Haptics.tap()
        publishToWatch()
    }

    func select(_ entry: WorkoutExercise) {
        guard let session, session.currentEntryID != entry.id else { return }
        session.currentEntryID = entry.id
        workouts.save()
        refreshDraft()
        Haptics.tick()
        publishToWatch()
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
        publishToWatch()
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

    // MARK: Séries

    /// Enregistre la série avec les valeurs des steppers et démarre le repos.
    func validateSet() {
        guard let session, let entry = currentEntry else { return }
        workouts.completeSet(in: entry, reps: draftReps, weight: draftWeight)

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
        publishToWatch()
    }

    /// Ajoute une série planifiée avec les valeurs actuelles des steppers.
    func addPlannedSet() {
        guard let entry = currentEntry else { return }
        workouts.addPlannedSet(to: entry, reps: draftReps, weight: draftWeight)
        Haptics.tap()
        publishToWatch()
    }

    func updateSet(_ set: ExerciseSet, reps: Int, weight: Double) {
        workouts.updateSet(set, reps: reps, weight: weight)
        if set.isCompleted, let exercise = set.entry?.exercise {
            records.refresh(for: exercise)
        }
        refreshDraft()
        publishToWatch()
    }

    func deleteSet(_ set: ExerciseSet) {
        let exercise = set.entry?.exercise
        workouts.deleteSet(set)
        if let exercise { records.refresh(for: exercise) }
        Haptics.tap()
        refreshDraft()
        publishToWatch()
    }

    func moveSets(in entry: WorkoutExercise, from source: IndexSet, to destination: Int) {
        workouts.moveSets(in: entry, from: source, to: destination)
        refreshDraft()
    }

    // MARK: Montre

    func watchSnapshot() -> WatchSnapshot {
        guard isActive, let entry = currentEntry else {
            return WatchSnapshot(isSessionActive: isActive, timer: restTimer.state)
        }
        return WatchSnapshot(
            isSessionActive: true,
            exerciseName: entry.displayName,
            muscles: entry.exercise?.musclesDescription,
            nextSetNumber: nextSetNumber,
            completedSetCount: entry.completedSets.count,
            suggestedReps: draftReps,
            suggestedWeight: draftWeight,
            timer: restTimer.state,
            hasNextExercise: hasNextExercise
        )
    }

    func handle(_ command: WatchCommand) {
        switch command {
        case let .completeSet(reps, weight):
            draftReps = reps
            draftWeight = weight
            validateSet()
        case .nextExercise:
            if hasNextExercise { goToNextExercise() }
        case .skipRest:
            restTimer.skip()
        case let .addRest(seconds):
            restTimer.add(seconds: TimeInterval(seconds))
        case .requestSnapshot:
            publishToWatch()
        }
    }

    // MARK: Privé

    /// Recalcule la dernière performance et les valeurs proposées pour la prochaine série.
    private func refreshDraft() {
        guard let entry = currentEntry, let exercise = entry.exercise else {
            lastPerformance = nil
            return
        }
        lastPerformance = workouts.lastPerformance(for: exercise, excluding: session)
        if let planned = entry.orderedSets.first(where: { !$0.isCompleted }) {
            draftReps = planned.reps
            draftWeight = planned.weight
            return
        }
        let suggestion = SetPrefill.suggestion(
            currentSets: entry.completedSets.map(\.snapshot),
            lastSessionSets: lastPerformance?.sets ?? []
        )
        draftReps = suggestion.reps
        draftWeight = suggestion.weight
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

    func dismissCelebration() {
        celebrationTask?.cancel()
        celebration = nil
    }

    private func publishToWatch() {
        connectivity.send(watchSnapshot())
    }
}
