import UIKit
import GymCore

/// Empêche la mise en veille de l'écran pendant une séance active (voir `ScreenAwakePolicy`).
@MainActor
final class ScreenAwakeService {
    private(set) var isKeepingAwake = false

    func update(sessionActive: Bool, settingEnabled: Bool, appActive: Bool) {
        let keepAwake = ScreenAwakePolicy.shouldKeepAwake(
            sessionActive: sessionActive,
            settingEnabled: settingEnabled,
            appActive: appActive
        )
        isKeepingAwake = keepAwake
        UIApplication.shared.isIdleTimerDisabled = keepAwake
    }
}
