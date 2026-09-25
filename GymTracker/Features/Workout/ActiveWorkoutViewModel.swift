import Foundation
import Observation
import GymCore

/// Records battus à célébrer à l'écran.
struct RecordCelebration: Identifiable, Equatable {
    let id = UUID()
    let exerciseName: String
    let kinds: [RecordKind]
}

/// Dernière validation, annulable pendant quelques secondes.
struct UndoableValidation: Identifiable, Equatable {
    let id = UUID()
    let setID: UUID
    let setNumber: Int
    let summary: String
}

/// ViewModel de la séance en cours (instance unique, détenue par `AppServices`) :
/// séance active, exercice affiché, valeurs de la série en préparation, repos.
///
/// Boucle d'une série (docs/UX_SEANCE.md) : valeurs préparées → ajustement → validation (sauvegarde
/// immédiate) → série suivante préparée avec les mêmes valeurs. Le repos ne démarre que sur `startRest()`.
@MainActor
@Observable
final class ActiveWorkoutViewModel {
    /// Délai pendant lequel une seconde validation est ignorée.
    static let doubleTapInterval: TimeInterval = 0.6
    /// Durée pendant laquelle une validation peut être annulée.
    static let undoWindow: TimeInterval = 4

    private(set) var session: WorkoutSession?
    private(set) var draftReps: Int = 10
    private(set) var draftWeight: Double = 20
    private(set) var draftDuration: Int = 30
    private(set) var draftRIR: Int?
    private(set) var lastPerformance: LastPerformance?
    private(set) var celebration: RecordCelebration?
    private(set) var undoable: UndoableValidation?
    /// Gros bouton « Démarrer le repos » affiché après une validation.
    private(set) var isRestPromptVisible = false
    var isPickerPresented = false

    let restTimer: RestTimerController
    private let workouts: WorkoutService
    private let records: PersonalRecordService
    private let library: ExerciseLibraryService
    private let notifications: NotificationService
    private let defaults: UserDefaults
    private let now: () -> Date
    @ObservationIgnored private var celebrationTask: Task<Void, Never>?
    @ObservationIgnored private var undoTask: Task<Void, Never>?
    @ObservationIgnored private var lastValidationAt: Date?
    /// Exercice de la dernière validation : c'est son repos que lance « Démarrer le repos ».
    @ObservationIgnored private var lastValidatedEntryID: UUID?

    init(
        workouts: WorkoutService,
        records: PersonalRecordService,
        library: ExerciseLibraryService,
        restTimer: RestTimerController,
        notifications: NotificationService,
        defaults: UserDefaults = .standard,
        now: @escaping () -> Date = Date.init
    ) {
        self.workouts = workouts
        self.records = records
        self.library = library
        self.restTimer = restTimer
        self.notifications = notifications
        self.defaults = defaults
        self.now = now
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

    var nextEntry: WorkoutExercise? {
        guard let current = currentEntry, let index = entries.firstIndex(where: { $0.id == current.id }),
              index + 1 < entries.count else { return nil }
        return entries[index + 1]
    }

    var hasNextExercise: Bool { nextEntry != nil }

    /// Rang (1-based) de la série en préparation.
    var nextSetNumber: Int {
        (currentEntry?.completedSets.count ?? 0) + 1
    }

    var weightStep: Double {
        currentEntry?.exercise?.weightIncrement ?? WeightIncrement.default
    }

    var durationStep: Int {
        SetValueRules.durationStep(for: currentEntry?.movement ?? .isolation)
    }

    /// Le RIR s'applique à l'exercice affiché (réglage global à part).
    var isRIRApplicable: Bool {
        guard let entry = currentEntry else { return false }
        return RIR.isApplicable(tracking: entry.tracking, movement: entry.movement)
    }

    private var isRIRRecorded: Bool { isRIRApplicable && AppSettings.isRIREnabled(defaults) }

    /// Une série sans répétition (ou sans durée) n'a pas de sens.
    var canValidate: Bool {
        guard currentEntry != nil else { return false }
        if tracking.usesReps && draftReps == 0 { return false }
        if tracking.usesDuration && draftDuration == 0 { return false }
        return true
    }

    /// Valeurs affichées sur le bouton de validation : « 80 kg × 8 · RIR 2 ».
    var draftSummary: String {
        SetFormatter.validationSummary(
            reps: draftReps,
            weight: draftWeight,
            durationSeconds: draftDuration,
            rir: isRIRRecorded ? draftRIR : nil,
            tracking: tracking
        )
    }

    /// Série de même rang lors de la dernière séance (colonne « précédent »).
    func previousSet(rank: Int) -> SetSnapshot? {
        guard let sets = lastPerformance?.sets, rank >= 1, rank <= sets.count else { return nil }
        return sets[rank - 1]
    }

    func previousSummary(rank: Int) -> String? {
        guard let set = previousSet(rank: rank), let performance = lastPerformance else { return nil }
        return SetFormatter.compact(set, tracking: performance.tracking)
    }

    /// Repos de l'exercice affiché.
    var currentRestDuration: RestDuration {
        currentEntry?.exercise?.restDuration ?? .default
    }

    /// Repos que lance « Démarrer le repos » : celui de l'exercice de la dernière validation.
    var pendingRestDuration: RestDuration {
        restEntry?.exercise?.restDuration ?? currentRestDuration
    }

    private var restEntry: WorkoutExercise? {
        guard let id = lastValidatedEntryID else { return currentEntry }
        return entries.first { $0.id == id } ?? currentEntry
    }

    // MARK: Cycle de vie

    func restore() {
        session = workouts.activeSession()
        restTimer.restore(for: session)
        refreshDraft()
    }

    func startSession() {
        session = workouts.startSession()
        resetTransientState()
        Haptics.success()
        isPickerPresented = true
    }

    /// Démarre une nouvelle séance avec les exercices de `source`, sans recopier ses séries.
    @discardableResult
    func repeatSession(_ source: WorkoutSession) -> Bool {
        guard !isActive, let session = workouts.startSession(repeating: source, at: now()) else { return false }
        self.session = session
        resetTransientState()
        refreshDraft()
        Haptics.success()
        if session.orderedEntries.isEmpty { isPickerPresented = true }
        return true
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
        resetTransientState()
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
        resetTransientState()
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
        guard let next = nextEntry else {
            isPickerPresented = true
            return
        }
        select(next)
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

    // MARK: Contrôles de la série en préparation

    func stepReps(_ direction: Int, multiplier: Int = 1) {
        draftReps = SetValueRules.steppingReps(draftReps, by: direction * multiplier)
    }

    func stepWeight(_ direction: Int, multiplier: Int = 1) {
        draftWeight = SetValueRules.steppingWeight(draftWeight, step: weightStep * Double(multiplier), direction: direction)
    }

    func stepDuration(_ direction: Int, multiplier: Int = 1) {
        draftDuration = SetValueRules.steppingDuration(draftDuration, step: durationStep * multiplier, direction: direction)
    }

    /// Pastille RIR : toucher la valeur déjà sélectionnée revient à « non renseigné ».
    func toggleRIR(_ value: Int) {
        draftRIR = RIR.toggled(current: draftRIR, tapped: value)
        Haptics.tick()
    }

    // MARK: Séries

    /// Enregistre la série avec les valeurs préparées. Ne démarre pas le repos :
    /// le bouton « Démarrer le repos » apparaît. Une seconde validation trop rapprochée est ignorée.
    func validateSet() {
        guard let entry = currentEntry, canValidate else { return }
        let date = now()
        if let last = lastValidationAt, date.timeIntervalSince(last) < Self.doubleTapInterval { return }
        lastValidationAt = date

        let mode = entry.tracking
        let setNumber = nextSetNumber
        let summary = draftSummary
        let set = workouts.completeSet(
            in: entry,
            reps: mode.usesReps ? draftReps : 0,
            weight: mode.usesWeight ? draftWeight : 0,
            durationSeconds: mode.usesDuration ? draftDuration : 0,
            rir: isRIRRecorded ? draftRIR : nil,
            at: date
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

        // La validation marque la fin du repos précédent ; le suivant se lance à la demande.
        restTimer.cancel()
        lastValidatedEntryID = entry.id
        isRestPromptVisible = true
        offerUndo(UndoableValidation(setID: set.id, setNumber: setNumber, summary: summary))
        refreshDraft()
    }

    /// Annule la dernière validation (dans la fenêtre de 4 s) et remet ses valeurs dans les contrôles.
    func undoLastValidation() {
        guard let undoable, let entry = entries.first(where: { entry in entry.orderedSets.contains { $0.id == undoable.setID } }),
              let set = entry.orderedSets.first(where: { $0.id == undoable.setID }) else {
            clearUndo()
            return
        }
        let restored = SetSuggestion(reps: set.reps, weight: set.weight, durationSeconds: set.durationSeconds, rir: set.rir)
        workouts.deleteSet(set)
        if let exercise = entry.exercise { records.refresh(for: exercise) }
        clearUndo()
        if !restTimer.isVisible { isRestPromptVisible = false }
        lastValidationAt = nil
        if session?.currentEntryID != entry.id {
            session?.currentEntryID = entry.id
            workouts.save()
        }
        refreshDraft()
        apply(restored, for: entry)
        Haptics.warning()
    }

    func updateSet(_ set: ExerciseSet, reps: Int, weight: Double, durationSeconds: Int, rir: Int?) {
        workouts.updateSet(set, reps: reps, weight: weight, durationSeconds: durationSeconds, rir: rir)
        if set.isCompleted, let exercise = set.entry?.exercise {
            records.refresh(for: exercise)
        }
        refreshDraft()
    }

    func deleteSet(_ set: ExerciseSet) {
        let exercise = set.entry?.exercise
        if undoable?.setID == set.id { clearUndo() }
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

    // MARK: Repos

    /// Action « Démarrer le repos » : seul moyen de lancer le chrono.
    func startRest() {
        guard let session else { return }
        let entry = restEntry
        isRestPromptVisible = false
        restTimer.start(
            duration: pendingRestDuration.timeInterval,
            exerciseName: entry?.displayName ?? "",
            in: session
        )
        Task { await notifications.requestAuthorizationIfNeeded() }
    }

    func restartRest() {
        isRestPromptVisible = false
        restTimer.restart()
    }

    /// Arrête le repos ou ferme le bandeau de dépassement.
    func stopRest() {
        isRestPromptVisible = false
        restTimer.stop()
    }

    func dismissRestPrompt() {
        isRestPromptVisible = false
    }

    /// Durée de repos choisie parmi les 8 valeurs : enregistrée sur l'exercice affiché,
    /// appliquée aux séries suivantes et aux prochaines séances. Le chrono en cours n'est pas modifié.
    func setRestDuration(_ duration: RestDuration) {
        guard let exercise = currentEntry?.exercise, exercise.restDuration != duration else { return }
        exercise.restDuration = duration
        library.updateCustomizationFlag(exercise)
        library.save()
        Haptics.tick()
    }

    // MARK: Privé

    /// Recalcule la dernière performance et les valeurs de la série en préparation.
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
        let suggestion = SetPrefill.suggestion(
            currentSets: entry.completedSets.map(\.snapshot),
            lastSessionSets: lastPerformance?.sets ?? [],
            fallback: .fallback(for: entry.tracking, movement: entry.movement)
        )
        apply(suggestion, for: entry)
    }

    private func apply(_ suggestion: SetSuggestion, for entry: WorkoutExercise) {
        let fallback = SetSuggestion.fallback(for: entry.tracking, movement: entry.movement)
        draftReps = suggestion.reps > 0 ? suggestion.reps : fallback.reps
        draftWeight = suggestion.weight
        draftDuration = suggestion.durationSeconds > 0 ? suggestion.durationSeconds : fallback.durationSeconds
        draftRIR = RIR.clamped(suggestion.rir)
    }

    private func resetTransientState() {
        isRestPromptVisible = false
        lastValidatedEntryID = nil
        lastValidationAt = nil
        clearUndo()
    }

    private func offerUndo(_ validation: UndoableValidation) {
        undoable = validation
        undoTask?.cancel()
        undoTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.undoWindow))
            guard !Task.isCancelled, self?.undoable?.id == validation.id else { return }
            self?.undoable = nil
        }
    }

    private func clearUndo() {
        undoTask?.cancel()
        undoable = nil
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
