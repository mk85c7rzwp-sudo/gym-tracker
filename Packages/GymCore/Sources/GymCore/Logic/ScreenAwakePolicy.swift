import Foundation

/// Faut-il empêcher la mise en veille de l'écran ?
/// Uniquement pendant une séance active, app au premier plan, et si le réglage est activé.
public enum ScreenAwakePolicy {
    public static func shouldKeepAwake(sessionActive: Bool, settingEnabled: Bool, appActive: Bool) -> Bool {
        sessionActive && settingEnabled && appActive
    }
}
