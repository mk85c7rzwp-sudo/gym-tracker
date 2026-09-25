import SwiftUI

/// Palette et métriques de l'application. Thème sombre, accent bleu électrique.
enum Theme {
    static let accent = Color(red: 0.12, green: 0.46, blue: 1.0)          // #1F75FF
    static let accentBright = Color(red: 0.36, green: 0.62, blue: 1.0)
    static let accentSoft = accent.opacity(0.18)

    static let background = Color(red: 0.035, green: 0.039, blue: 0.051)  // #090A0D
    static let surface = Color(red: 0.086, green: 0.094, blue: 0.118)     // #16181E
    static let surfaceElevated = Color(red: 0.125, green: 0.137, blue: 0.169)
    static let stroke = Color.white.opacity(0.07)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.62)
    static let textTertiary = Color.white.opacity(0.38)

    static let success = Color(red: 0.19, green: 0.84, blue: 0.52)
    static let danger = Color(red: 1.0, green: 0.33, blue: 0.33)
    static let record = Color(red: 1.0, green: 0.78, blue: 0.22)

    enum Radius {
        static let card: CGFloat = 22
        static let button: CGFloat = 18
        static let chip: CGFloat = 14
    }

    enum Metrics {
        /// Hauteur des gros boutons utilisés pendant l'effort.
        static let bigButton: CGFloat = 62
        static let stepperButton: CGFloat = 60
        static let horizontalPadding: CGFloat = 16
    }
}

extension Font {
    /// Chiffres arrondis à chasse fixe : les valeurs ne « sautent » pas quand elles changent.
    static func number(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded).monospacedDigit()
    }

    static func rounded(_ style: Font.TextStyle, weight: Font.Weight = .semibold) -> Font {
        .system(style, design: .rounded, weight: weight)
    }
}

extension View {
    /// Carte standard.
    func card(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .strokeBorder(Theme.stroke)
            )
    }

    /// Fond de l'application.
    func appBackground() -> some View {
        self.background(Theme.background.ignoresSafeArea())
    }
}
