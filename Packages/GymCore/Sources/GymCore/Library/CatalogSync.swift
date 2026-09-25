import Foundation

/// Ce qu'il faut faire pour aligner la base locale sur la bibliothèque intégrée.
public struct CatalogSyncPlan: Equatable, Sendable {
    /// Exercices intégrés absents de la base : à insérer.
    public var toInsert: [ExerciseDefinition]
    /// Exercices intégrés présents et non personnalisés : leurs valeurs d'origine sont mises à jour.
    public var toRefresh: [ExerciseDefinition]

    public var isEmpty: Bool { toInsert.isEmpty && toRefresh.isEmpty }
}

public enum CatalogSync {
    /// Calcule la synchronisation. Idempotent : les exercices sont reconnus par leur identifiant stable,
    /// jamais par leur nom, et rien n'est jamais supprimé.
    ///
    /// - Parameters:
    ///   - existing: identifiants intégrés déjà en base → l'utilisateur a-t-il personnalisé l'exercice ?
    ///   - storedVersion: version de la bibliothèque lors de la dernière synchronisation (`nil` = jamais).
    public static func plan(
        definitions: [ExerciseDefinition],
        existing: [String: Bool],
        storedVersion: Int?,
        currentVersion: Int
    ) -> CatalogSyncPlan {
        let toInsert = definitions.filter { existing[$0.id] == nil }
        let needsRefresh = (storedVersion ?? 0) < currentVersion
        let toRefresh = needsRefresh
            ? definitions.filter { existing[$0.id] == false }
            : []
        return CatalogSyncPlan(toInsert: toInsert, toRefresh: toRefresh)
    }
}
