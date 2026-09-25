import Foundation

/// Réglages de l'utilisateur (UserDefaults). Les vues les lisent via `@AppStorage` avec les mêmes clés.
enum AppSettings {
    /// Afficher et enregistrer le RIR (activé par défaut).
    static let rirEnabledKey = "settings.rirEnabled"
    /// Empêcher la mise en veille pendant une séance (activé par défaut).
    static let keepScreenAwakeKey = "settings.keepScreenAwake"

    static func isRIREnabled(_ defaults: UserDefaults = .standard) -> Bool {
        (defaults.object(forKey: rirEnabledKey) as? Bool) ?? true
    }

    static func isKeepScreenAwakeEnabled(_ defaults: UserDefaults = .standard) -> Bool {
        (defaults.object(forKey: keepScreenAwakeKey) as? Bool) ?? true
    }
}
