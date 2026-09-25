import SwiftUI
import GymCore

/// Pastille de repos visible hors de l'écran de l'exercice (liste d'exercices, autres onglets).
/// N'apparaît que pendant une séance, quand un repos est en cours, en pause ou en dépassement.
struct MiniRestTimer: View {
    @Environment(AppServices.self) private var services
    var onTap: (() -> Void)?

    var body: some View {
        let timer = services.restTimer
        if services.activeWorkout.isActive, let state = timer.state {
            TimelineView(.periodic(from: .now, by: 0.5)) { context in
                let phase = timer.phase(at: context.date)
                let isOvertime = phase == .overtime
                Button {
                    onTap?()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: phase == .paused ? "pause.fill" : "timer")
                        Text(isOvertime
                             ? DurationFormatter.overtime(state.overtime(at: context.date))
                             : DurationFormatter.clock(state.remaining(at: context.date)))
                            .font(.number(17, weight: .bold))
                        Text(isOvertime ? "Repos terminé" : "Repos")
                            .font(.rounded(.subheadline, weight: .semibold))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 44)
                    .foregroundStyle(isOvertime ? Theme.success : Theme.textPrimary)
                    .background(Capsule().fill(Theme.surfaceElevated))
                    .overlay(Capsule().strokeBorder(isOvertime ? Theme.success.opacity(0.5) : Theme.accent.opacity(0.5)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isOvertime ? "Repos terminé" : "Repos restant \(DurationFormatter.clock(state.remaining(at: context.date)))")
            }
            .padding(.vertical, 6)
            .transition(.opacity)
        }
    }
}
