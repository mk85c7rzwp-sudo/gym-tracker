import UIKit

/// Retours haptiques centralisés. Chaque interaction importante a sa signature.
@MainActor
enum Haptics {
    private static let selection = UISelectionFeedbackGenerator()
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let medium = UIImpactFeedbackGenerator(style: .medium)
    private static let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private static let notification = UINotificationFeedbackGenerator()

    /// Incrément d'un stepper.
    static func tick() { selection.selectionChanged() }

    /// Appui sur un bouton secondaire.
    static func tap() { light.impactOccurred() }

    /// Série validée.
    static func setCompleted() { medium.impactOccurred(intensity: 1) }

    static func success() { notification.notificationOccurred(.success) }

    static func warning() { notification.notificationOccurred(.warning) }

    /// Nouveau record personnel.
    static func record() {
        notification.notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { heavy.impactOccurred() }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) { heavy.impactOccurred() }
    }

    /// Fin du repos : motif long et reconnaissable même en mouvement.
    static func restFinished() {
        notification.notificationOccurred(.warning)
        for (index, delay) in [0.25, 0.5, 0.75].enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                heavy.impactOccurred(intensity: index == 2 ? 1 : 0.8)
            }
        }
    }
}
