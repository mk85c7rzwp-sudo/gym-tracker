import SwiftUI

/// Saisie sans clavier : [−] valeur [+], appui long accéléré.
struct ValueStepper: View {
    let value: String
    let unit: String
    var onDecrement: (_ multiplier: Int) -> Void
    var onIncrement: (_ multiplier: Int) -> Void
    var height: CGFloat = Theme.Metrics.stepperButton

    var body: some View {
        HStack(spacing: 12) {
            RepeatButton(action: onDecrement) {
                stepperGlyph("minus")
            }
            .accessibilityLabel("Diminuer \(unit)")

            VStack(spacing: 0) {
                Text(value)
                    .font(.number(36, weight: .heavy))
                    .foregroundStyle(Theme.textPrimary)
                    .contentTransition(.numericText())
                    .animation(.snappy(duration: 0.15), value: value)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(unit)
                    .font(.rounded(.caption, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)
                    .textCase(.uppercase)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)

            RepeatButton(action: onIncrement) {
                stepperGlyph("plus")
            }
            .accessibilityLabel("Augmenter \(unit)")
        }
        .frame(height: height)
    }

    private func stepperGlyph(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 24, weight: .bold))
            .foregroundStyle(Theme.accentBright)
            .frame(width: height * 1.35, height: height)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous)
                    .fill(Theme.accentSoft)
            )
    }
}
