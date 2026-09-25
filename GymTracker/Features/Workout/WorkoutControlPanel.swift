import SwiftUI
import GymCore

/// Panneau fixé en bas de l'écran (zone du pouce), de haut en bas :
/// repos · contrôles de la série · RIR · « Valider » en pleine largeur tout en bas.
struct WorkoutControlPanel: View {
    let viewModel: ActiveWorkoutViewModel
    @AppStorage(AppSettings.rirEnabledKey) private var rirEnabled = true

    var body: some View {
        VStack(spacing: 10) {
            RestTimerBar(viewModel: viewModel)

            SetValueSteppers(
                tracking: viewModel.tracking,
                reps: viewModel.draftReps,
                weight: viewModel.draftWeight,
                durationSeconds: viewModel.draftDuration,
                onReps: { delta in viewModel.stepReps(delta > 0 ? 1 : -1, multiplier: abs(delta)) },
                onWeight: { direction, multiplier in viewModel.stepWeight(direction, multiplier: multiplier) },
                onDuration: { direction, multiplier in viewModel.stepDuration(direction, multiplier: multiplier) }
            )

            if rirEnabled && viewModel.isRIRApplicable {
                RIRSelector(value: viewModel.draftRIR) { viewModel.toggleRIR($0) }
            }

            Button {
                viewModel.validateSet()
            } label: {
                VStack(spacing: 2) {
                    Label("Valider série \(viewModel.nextSetNumber)", systemImage: "checkmark")
                        .font(.rounded(.headline, weight: .bold))
                    Text(viewModel.draftSummary)
                        .font(.number(15, weight: .semibold))
                        .opacity(0.85)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            }
            .buttonStyle(PrimaryButtonStyle(color: viewModel.canValidate ? Theme.accent : Theme.surfaceElevated, height: 68))
            .disabled(!viewModel.canValidate)
            .accessibilityLabel("Valider la série \(viewModel.nextSetNumber), \(viewModel.draftSummary)")
        }
        .padding(.horizontal, Theme.Metrics.horizontalPadding)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous)
                .fill(Theme.surface)
                .shadow(color: .black.opacity(0.5), radius: 20, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            if let undoable = viewModel.undoable {
                UndoToast(undoable: undoable) { viewModel.undoLastValidation() }
                    .offset(y: -58)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy(duration: 0.2), value: viewModel.undoable)
    }
}

/// « Série 3 enregistrée · Annuler », visible 4 secondes après une validation.
struct UndoToast: View {
    let undoable: UndoableValidation
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Theme.success)
            Text("Série \(undoable.setNumber) enregistrée")
                .font(.rounded(.subheadline, weight: .semibold))
                .lineLimit(1)
            Spacer(minLength: 8)
            Button("Annuler", action: onUndo)
                .font(.rounded(.subheadline, weight: .bold))
                .foregroundStyle(Theme.accentBright)
                .frame(minHeight: 44)
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(Theme.stroke))
        .padding(.horizontal, Theme.Metrics.horizontalPadding)
    }
}

/// Bandeau du repos : démarrage manuel, pause / reprise, recommencer, ±15 s, arrêt, dépassement.
/// Appui long : durée de repos de l'exercice.
struct RestTimerBar: View {
    let viewModel: ActiveWorkoutViewModel

    private var timer: RestTimerController { viewModel.restTimer }

    var body: some View {
        Group {
            if let state = timer.state {
                TimelineView(.periodic(from: .now, by: 0.25)) { context in
                    if timer.phase(at: context.date) == .overtime {
                        overtime(state, now: context.date)
                    } else {
                        running(state, now: context.date)
                    }
                }
            } else if viewModel.isRestPromptVisible {
                startPrompt
            } else {
                idle
            }
        }
        .frame(height: 58)
        .contextMenu {
            RestDurationMenuItems(current: viewModel.pendingRestDuration) { viewModel.setRestDuration($0) }
        }
        .animation(.snappy(duration: 0.2), value: timer.state == nil)
        .animation(.snappy(duration: 0.2), value: viewModel.isRestPromptVisible)
    }

    /// Gros bouton après une validation.
    private var startPrompt: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.startRest()
            } label: {
                Label("Démarrer le repos · \(viewModel.pendingRestDuration.label)", systemImage: "play.fill")
                    .font(.rounded(.headline, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous)
                            .fill(Theme.accent.gradient)
                    )
            }
            .buttonStyle(.plain)

            Button {
                viewModel.dismissRestPrompt()
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(CircleButtonStyle(size: 46))
            .accessibilityLabel("Masquer")
        }
    }

    /// Hors repos : un tap démarre le repos de l'exercice.
    private var idle: some View {
        Button {
            viewModel.startRest()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "timer")
                Text("Repos \(viewModel.currentRestDuration.label)")
                    .font(.rounded(.subheadline, weight: .semibold))
                Spacer()
                Label("Démarrer", systemImage: "play.fill")
                    .font(.rounded(.subheadline, weight: .bold))
                    .foregroundStyle(Theme.accentBright)
            }
            .foregroundStyle(Theme.textSecondary)
            .padding(.horizontal, 14)
            .frame(maxHeight: .infinity)
            .background(Theme.surfaceElevated.opacity(0.6), in: RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Appui long pour changer la durée de repos")
    }

    private func running(_ state: RestTimerState, now: Date) -> some View {
        let remaining = state.remaining(at: now)
        let progress = state.progress(at: now)
        let tint = remaining <= 10 && !state.isPaused ? Theme.success : Theme.accent

        return HStack(spacing: 8) {
            Button {
                timer.togglePause()
            } label: {
                ZStack {
                    Circle().stroke(Theme.stroke, lineWidth: 4)
                    Circle()
                        .trim(from: 0, to: 1 - progress)
                        .stroke(tint, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Image(systemName: state.isPaused ? "play.fill" : "pause.fill")
                        .font(.system(size: 13, weight: .bold))
                }
                .frame(width: 42, height: 42)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(state.isPaused ? "Reprendre le repos" : "Mettre le repos en pause")

            VStack(alignment: .leading, spacing: 0) {
                Text(state.isPaused ? "EN PAUSE" : "REPOS")
                    .font(.rounded(.caption2, weight: .bold))
                    .foregroundStyle(Theme.textSecondary)
                Text(DurationFormatter.clock(remaining))
                    .font(.number(28, weight: .heavy))
                    .foregroundStyle(tint == Theme.success ? Theme.success : Theme.textPrimary)
                    .contentTransition(.numericText(countsDown: true))
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Repos restant \(DurationFormatter.clock(remaining))")

            Spacer(minLength: 2)

            Button("−15") { timer.add(seconds: -15) }
                .buttonStyle(CircleButtonStyle(size: 44))
                .accessibilityLabel("Retirer 15 secondes")
            Button("+15") { timer.add(seconds: 15) }
                .buttonStyle(CircleButtonStyle(size: 44))
                .accessibilityLabel("Ajouter 15 secondes")
            Button {
                viewModel.restartRest()
            } label: {
                Image(systemName: "arrow.counterclockwise")
            }
            .buttonStyle(CircleButtonStyle(size: 44))
            .accessibilityLabel("Recommencer le repos")
            Button {
                viewModel.stopRest()
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(CircleButtonStyle(size: 44, fill: Theme.accentSoft))
            .accessibilityLabel("Arrêter le repos")
        }
        .padding(.horizontal, 8)
        .background(alignment: .leading) {
            GeometryReader { proxy in
                Rectangle()
                    .fill(tint.opacity(0.14))
                    .frame(width: proxy.size.width * progress)
            }
        }
        .background(Theme.surfaceElevated)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous))
    }

    /// Repos terminé : dépassement « +0:42 » jusqu'à la prochaine validation, un redémarrage ou la fermeture.
    private func overtime(_ state: RestTimerState, now: Date) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "bolt.fill")
                .foregroundStyle(Theme.success)
            VStack(alignment: .leading, spacing: 0) {
                Text("REPOS TERMINÉ")
                    .font(.rounded(.caption2, weight: .bold))
                    .foregroundStyle(Theme.success)
                Text(DurationFormatter.overtime(state.overtime(at: now)))
                    .font(.number(28, weight: .heavy))
                    .foregroundStyle(Theme.textPrimary)
            }
            .accessibilityElement(children: .combine)
            Spacer()
            Button {
                viewModel.restartRest()
            } label: {
                Image(systemName: "arrow.counterclockwise")
            }
            .buttonStyle(CircleButtonStyle(size: 44))
            .accessibilityLabel("Relancer le repos")
            Button {
                viewModel.stopRest()
            } label: {
                Image(systemName: "xmark")
            }
            .buttonStyle(CircleButtonStyle(size: 44, fill: Theme.accentSoft))
            .accessibilityLabel("Fermer")
        }
        .padding(.horizontal, 12)
        .frame(maxHeight: .infinity)
        .background(Theme.success.opacity(0.14), in: RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous))
    }
}
