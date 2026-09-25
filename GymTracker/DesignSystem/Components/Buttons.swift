import SwiftUI

/// Gros bouton plein, accent bleu électrique.
struct PrimaryButtonStyle: ButtonStyle {
    var color: Color = Theme.accent
    var height: CGFloat = Theme.Metrics.bigButton

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.rounded(.headline, weight: .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous)
                    .fill(color.gradient)
            )
            .shadow(color: color.opacity(configuration.isPressed ? 0.1 : 0.35), radius: 14, y: 6)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// Bouton secondaire sur surface.
struct SecondaryButtonStyle: ButtonStyle {
    var height: CGFloat = Theme.Metrics.bigButton
    var foreground: Color = Theme.textPrimary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.rounded(.headline, weight: .semibold))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous)
                    .fill(configuration.isPressed ? Theme.surfaceElevated.opacity(0.7) : Theme.surfaceElevated)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// Petit bouton rond (chrono, actions rapides).
struct CircleButtonStyle: ButtonStyle {
    var size: CGFloat = 44
    var fill: Color = Theme.surfaceElevated

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.rounded(.subheadline, weight: .bold))
            .foregroundStyle(Theme.textPrimary)
            .frame(width: size, height: size)
            .background(Circle().fill(fill))
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
