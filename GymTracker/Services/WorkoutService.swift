import Foundation
import SwiftData
import GymCore

/// Dernière performance connue d'un exercice.
struct LastPerformance: Equatable {
    var date: Date
    var sets: [SetSnapshot]
    var tracking: TrackingMode
}

/// Opérations de persistance sur les séances. Aucune dépendance à l'UI.
@MainActor
final class WorkoutService {
    let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: Séance

    func activeSession() -> WorkoutSession? {
        var descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.endedAt == nil },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    func startSession(at date: Date = Date()) -> WorkoutSession {
        if let existing = activeSession() { return existing }
        let session = WorkoutSession(startedAt: date)
        context.insert(session)
        save()
        return session
    }

    /// Termine la séance : supprime les séries planifiées non faites et les exercices vides.
    /// Retourne `false` (et supprime la séance) s'il n'y avait aucune série réalisée.
    @discardableResult
    func finishSession(_ session: WorkoutSession, at date: Date = Date()) -> Bool {
        for entry in session.entries {
            for set in entry.sets where !set.isCompleted {
                context.delete(set)
            }
            if !entry.hasCompletedSets {
                context.delete(entry)
            }
        }
        if let timer = session.restTimer {
            context.delete(timer)
            session.restTimer = nil
        }
        guard session.completedSetCount > 0 else {
            context.delete(session)
            save()
            return false
        }
        session.endedAt = date
        session.currentEntryID = nil
        if !session.isTitleCustom {
            session.title = session.generatedTitle
        }
        save()
        return true
    }

    func deleteSession(_ session: WorkoutSession) -> [Exercise] {
        let exercises = session.entries.compactMap(\.exercise)
        context.delete(session)
        save()
        return exercises
    }

    // MARK: Exercices de la séance

    @discardableResult
    func addExercise(_ exercise: Exercise, to session: WorkoutSession) -> WorkoutExercise {
        let order = (session.entries.map(\.order).max() ?? -1) + 1
        let entry = WorkoutExercise(snapshotOf: exercise, order: order)
        context.insert(entry)
        entry.exercise = exercise
        entry.session = session
        session.currentEntryID = entry.id
        save()
        return entry
    }

    func removeEntry(_ entry: WorkoutExercise) {
        let session = entry.session
        context.delete(entry)
        if let session {
            renumber(session.orderedEntries.filter { $0.id != entry.id })
            if session.currentEntryID == entry.id {
                session.currentEntryID = session.orderedEntries.last { $0.id != entry.id }?.id
            }
        }
        save()
    }

    func moveEntries(in session: WorkoutSession, from source: IndexSet, to destination: Int) {
        var entries = session.orderedEntries
        entries.reorder(fromOffsets: source, toOffset: destination)
        renumber(entries)
        save()
    }

    // MARK: Séries

    /// Valide une série : complète la première série planifiée si elle existe, sinon en crée une.
    @discardableResult
    func completeSet(
        in entry: WorkoutExercise,
        reps: Int,
        weight: Double,
        durationSeconds: Int = 0,
        at date: Date = Date()
    ) -> ExerciseSet {
        if let planned = entry.orderedSets.first(where: { !$0.isCompleted }) {
            planned.reps = reps
            planned.weight = weight
            planned.durationSeconds = durationSeconds
            planned.isCompleted = true
            planned.completedAt = date
            save()
            return planned
        }
        let set = ExerciseSet(
            order: nextSetOrder(in: entry),
            reps: reps,
            weight: weight,
            durationSeconds: durationSeconds,
            isCompleted: true,
            completedAt: date
        )
        context.insert(set)
        set.entry = entry
        save()
        return set
    }

    /// Ajoute une série planifiée (non réalisée).
    @discardableResult
    func addPlannedSet(to entry: WorkoutExercise, reps: Int, weight: Double, durationSeconds: Int = 0) -> ExerciseSet {
        let set = ExerciseSet(
            order: nextSetOrder(in: entry),
            reps: reps,
            weight: weight,
            durationSeconds: durationSeconds,
            isCompleted: false
        )
        context.insert(set)
        set.entry = entry
        save()
        return set
    }

    func updateSet(_ set: ExerciseSet, reps: Int, weight: Double, durationSeconds: Int) {
        set.reps = reps
        set.weight = weight
        set.durationSeconds = durationSeconds
        save()
    }

    func deleteSet(_ set: ExerciseSet) {
        let entry = set.entry
        context.delete(set)
        if let entry {
            renumber(entry.orderedSets.filter { $0.id != set.id })
        }
        save()
    }

    func moveSets(in entry: WorkoutExercise, from source: IndexSet, to destination: Int) {
        var sets = entry.orderedSets
        sets.reorder(fromOffsets: source, toOffset: destination)
        renumber(sets)
        save()
    }

    // MARK: Historique

    /// Dernière séance terminée où l'exercice a été réalisé (hors séance `excluding`).
    func lastPerformance(for exercise: Exercise, excluding session: WorkoutSession? = nil) -> LastPerformance? {
        let candidates = exercise.entries.filter { entry in
            guard let entrySession = entry.session, !entry.isDeleted else { return false }
            return entrySession.endedAt != nil && entrySession.id != session?.id && entry.hasCompletedSets
        }
        guard let latest = candidates.max(by: { ($0.session?.startedAt ?? .distantPast) < ($1.session?.startedAt ?? .distantPast) }),
              let date = latest.session?.startedAt else { return nil }
        return LastPerformance(date: date, sets: latest.completedSets.map(\.snapshot), tracking: latest.tracking)
    }

    /// Séries réalisées par séance terminée, pour les statistiques.
    func history(for exercise: Exercise) -> [ExerciseSessionSets] {
        var bySession: [UUID: [WorkoutExercise]] = [:]
        for entry in exercise.entries where !entry.isDeleted {
            guard let session = entry.session, session.endedAt != nil else { continue }
            bySession[session.id, default: []].append(entry)
        }
        return bySession.values.compactMap { entries in
            guard let date = entries.first?.session?.startedAt else { return nil }
            return ExerciseSessionSets(date: date, sets: entries.flatMap { $0.completedSets.map(\.snapshot) })
        }
    }

    // MARK: Privé

    private func nextSetOrder(in entry: WorkoutExercise) -> Int {
        (entry.orderedSets.map(\.order).max() ?? -1) + 1
    }

    private func renumber(_ sets: [ExerciseSet]) {
        for (index, set) in sets.enumerated() where set.order != index {
            set.order = index
        }
    }

    private func renumber(_ entries: [WorkoutExercise]) {
        for (index, entry) in entries.enumerated() where entry.order != index {
            entry.order = index
        }
    }

    func save() {
        do {
            try context.save()
        } catch {
            assertionFailure("Échec de la sauvegarde SwiftData : \(error)")
        }
    }
}
