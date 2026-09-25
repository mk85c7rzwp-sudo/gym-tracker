import Foundation
import SwiftData
import GymCore

/// Installe et met à jour la bibliothèque d'exercices intégrée.
///
/// - Premier lancement : insertion de tous les exercices.
/// - Mise à jour de l'app avec une nouvelle version de bibliothèque : ajout des nouveaux exercices,
///   mise à jour des valeurs d'origine des exercices que l'utilisateur n'a pas personnalisés.
/// - Les exercices sont reconnus par leur identifiant stable : aucun doublon, aucune suppression.
@MainActor
enum ExerciseLibrarySeeder {
    static let versionKey = "exerciseLibrary.version"

    @discardableResult
    static func sync(
        context: ModelContext,
        defaults: UserDefaults = .standard,
        definitions: [ExerciseDefinition] = ExerciseCatalog.all,
        version: Int = ExerciseCatalog.version
    ) -> CatalogSyncPlan {
        let storedVersion = defaults.object(forKey: versionKey) as? Int
        let descriptor = FetchDescriptor<Exercise>(predicate: #Predicate { $0.builtInID != nil })
        let builtIns = (try? context.fetch(descriptor)) ?? []

        var existing: [String: Exercise] = [:]
        for exercise in builtIns {
            guard let id = exercise.builtInID, existing[id] == nil else { continue }
            existing[id] = exercise
        }

        let plan = CatalogSync.plan(
            definitions: definitions,
            existing: existing.mapValues(\.isCustomized),
            storedVersion: storedVersion,
            currentVersion: version
        )
        for definition in plan.toInsert {
            context.insert(Exercise.builtIn(definition))
        }
        for definition in plan.toRefresh {
            existing[definition.id]?.apply(definition)
        }

        do {
            if context.hasChanges { try context.save() }
            defaults.set(version, forKey: versionKey)
        } catch {
            // La version n'est pas enregistrée : la synchronisation sera retentée au prochain lancement.
            assertionFailure("Échec de l'installation de la bibliothèque : \(error)")
        }
        return plan
    }
}
