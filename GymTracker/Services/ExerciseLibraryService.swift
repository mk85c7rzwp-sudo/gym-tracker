import Foundation
import SwiftData
import GymCore

/// Gestion de la bibliothèque : masquer, dupliquer, supprimer / archiver, restaurer.
/// Aucune de ces opérations ne modifie une séance passée.
@MainActor
final class ExerciseLibraryService {
    enum RemovalOutcome: Equatable {
        /// Exercice personnalisé jamais utilisé : supprimé définitivement.
        case deleted
        /// Exercice personnalisé présent dans l'historique : archivé.
        case archived
        /// Exercice intégré : masqué (jamais supprimé).
        case hidden
    }

    let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    /// Ce qui se passera si l'utilisateur demande la suppression.
    func removalOutcome(for exercise: Exercise) -> RemovalOutcome {
        if exercise.isBuiltIn { return .hidden }
        return exercise.isUsed ? .archived : .deleted
    }

    @discardableResult
    func remove(_ exercise: Exercise) -> RemovalOutcome {
        let outcome = removalOutcome(for: exercise)
        switch outcome {
        case .deleted: context.delete(exercise)
        case .archived: exercise.isArchived = true
        case .hidden: exercise.isHidden = true
        }
        save()
        return outcome
    }

    func setHidden(_ exercise: Exercise, _ hidden: Bool) {
        exercise.isHidden = hidden
        save()
    }

    func unarchive(_ exercise: Exercise) {
        exercise.isArchived = false
        save()
    }

    /// Copie personnalisée (utile pour créer une variante d'un exercice intégré).
    @discardableResult
    func duplicate(_ exercise: Exercise) -> Exercise {
        let copy = Exercise(
            name: uniqueName(for: "\(exercise.name) (copie)"),
            primaryMuscle: exercise.primaryMuscle,
            secondaryMuscles: exercise.secondaryMuscles,
            equipment: exercise.equipment,
            movement: exercise.movement,
            tracking: exercise.tracking,
            isUnilateral: exercise.isUnilateral,
            restDuration: exercise.restDuration,
            weightIncrement: exercise.weightIncrement,
            notes: exercise.notes
        )
        copy.aliases = exercise.aliases
        copy.instructions = exercise.instructions
        context.insert(copy)
        save()
        return copy
    }

    /// Restaure les valeurs d'origine d'un exercice intégré (les notes personnelles sont conservées).
    func restoreDefaults(_ exercise: Exercise) {
        guard let definition = exercise.definition else { return }
        exercise.apply(definition)
        exercise.isCustomized = false
        save()
    }

    /// À appeler après une modification : marque un exercice intégré comme personnalisé s'il diffère de l'origine.
    func updateCustomizationFlag(_ exercise: Exercise) {
        guard let definition = exercise.definition else { return }
        exercise.isCustomized = !exercise.matches(definition)
    }

    private func uniqueName(for base: String) -> String {
        let names = Set(((try? context.fetch(FetchDescriptor<Exercise>())) ?? []).map(\.name))
        guard names.contains(base) else { return base }
        var index = 2
        while names.contains("\(base) \(index)") { index += 1 }
        return "\(base) \(index)"
    }

    func save() {
        do {
            try context.save()
        } catch {
            assertionFailure("Échec de la sauvegarde SwiftData : \(error)")
        }
    }
}
