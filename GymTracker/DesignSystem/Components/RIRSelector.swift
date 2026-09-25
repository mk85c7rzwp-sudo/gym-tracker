import SwiftUI
import GymCore

/// Pastilles RIR 0…5+. Toucher la pastille sélectionnée revient à « non renseigné » (« RIR — »).
struct RIRSelector: View {
    let value: Int?
    let onTap: (Int) -> Void

    var body: some View {
        HStack(spacing: 6) {
            VStack(spacing: 0) {
                Text("RIR")
                    .font(.rounded(.caption, weight: .bold))
                Text(value.map(RIR.label) ?? "—")
                    .font(.number(13, weight: .semibold))
                    .foregroundStyle(value == nil ? Theme.textTertiary : Theme.accentBright)
            }
            .foregroundStyle(Theme.textSecondary)
            .frame(width: 38)
            .accessibilityHidden(true)

            ForEach(RIR.values, id: \.self) { rir in
                let isSelected = value == rir
                Button {
                    onTap(rir)
                } label: {
                    Text(RIR.label(rir))
                        .font(.number(17, weight: .bold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(isSelected ? Color.white : Theme.textPrimary)
                        .background(
                            RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous)
                                .fill(isSelected ? Theme.accent : Theme.surfaceElevated)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("RIR \(RIR.label(rir))")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityHint(isSelected ? "Touchez à nouveau pour ne pas renseigner le RIR" : "")
            }
        }
        .animation(.snappy(duration: 0.15), value: value)
    }
}
