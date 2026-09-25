import SwiftUI
import GymCore

/// Panneau de saisie fixé en bas de l'écran : chrono, reps, charge, actions.
struct WorkoutControlPanel: View {
    let viewModel: ActiveWorkoutViewModel

    var body: some View {
        VStack(spacing: 10) {
            RestTimerBar(
                timer: viewModel.restTimer,
                restDuration: viewModel.currentEntry?.exercise?.restDuration ?? .default
            )

            SetValueSteppers(
                tracking: viewModel.tracking,
                reps: viewModel.draftReps,
                weight: viewModel.draftWeight,
                durationSeconds: viewModel.draftDuration,
                onReps: { delta in viewModel.stepReps(delta > 0 ? 1 : -1, multiplier: abs(delta)) },
                onWeight: { direction, multiplier in viewModel.stepWeight(direction, multiplier: multiplier) },
                onDuration: { direction, multiplier in viewModel.stepDuration(direction, multiplier: multiplier) }
            )

            HStack(spacing: 10) {
                Button {
                    viewModel.addPlannedSet()
                } label: {
                    Label("Série", systemImage: "plus")
                }
                .buttonStyle(SecondaryButtonStyle())
                .frame(width: 118)
                .disabled(!viewModel.canValidate)
                .accessibilityLabel("Ajouter une série")

                Button {
                    viewModel.validateSet()
                } label: {
                    Label("Valider la série \(viewModel.nextSetNumber)", systemImage: "checkmark")
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .buttonStyle(PrimaryButtonStyle(color: viewModel.canValidate ? Theme.accent : Theme.surfaceElevated))
                .disabled(!viewModel.canValidate)
            }

            Button {
                Haptics.tap()
                viewModel.goToNextExercise()
            } label: {
                HStack(spacing: 8) {
                    Text(viewModel.hasNextExercise ? "Exercice suivant" : "Ajouter un exercice")
                    Image(systemName: viewModel.hasNextExercise ? "arrow.right" : "plus")
                }
            }
            .buttonStyle(SecondaryButtonStyle(height: 48, foreground: Theme.accentBright))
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
    }
}

/// Chrono de repos, toujours visible au-dessus des steppers.
struct RestTimerBar: View {
    let timer: RestTimerController
    let restDuration: RestDuration

    var body: some View {
        Group {
            if let state = timer.state {
                TimelineView(.periodic(from: .now, by: 0.25)) { context in
                    running(state, now: context.date)
                }
            } else if timer.justFinished {
                finished
            } else {
                idle
            }
        }
        .frame(height: 58)
        .animation(.snappy, value: timer.state == nil)
    }

    private func running(_ state: RestTimerState, now: Date) -> some View {
        let remaining = state.remaining(at: now)
        let progress = state.progress(at: now)
        let tint = remaining <= 10 ? Theme.success : Theme.accent

        return HStack(spacing: 10) {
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
                .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(state.isPaused ? "Reprendre le repos" : "Mettre le repos en pause")

            VStack(alignment: .leading, spacing: 0) {
                Text(state.isPaused ? "EN PAUSE" : "REPOS")
                    .font(.rounded(.caption2, weight: .bold))
                    .foregroundStyle(Theme.textSecondary)
                Text(DurationFormatter.clock(remaining))
                    .font(.number(30, weight: .heavy))
                    .foregroundStyle(tint == Theme.success ? Theme.success : Theme.textPrimary)
                    .contentTransition(.numericText(countsDown: true))
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Repos restant \(DurationFormatter.clock(remaining))")

            Spacer(minLength: 4)

            Button("−15") { timer.add(seconds: -15) }
                .buttonStyle(CircleButtonStyle(size: 46))
                .accessibilityLabel("Retirer 15 secondes")
            Button("+15") { timer.add(seconds: 15) }
                .buttonStyle(CircleButtonStyle(size: 46))
                .accessibilityLabel("Ajouter 15 secondes")
            Button {
                timer.skip()
            } label: {
                Image(systemName: "forward.end.fill")
            }
            .buttonStyle(CircleButtonStyle(size: 46, fill: Theme.accentSoft))
            .accessibilityLabel("Passer le repos")
        }
        .padding(.horizontal, 10)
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

    private var finished: some View {
        HStack(spacing: 10) {
            Image(systemName: "bolt.fill")
                .foregroundStyle(Theme.success)
                .symbolEffect(.pulse)
            Text("Repos terminé — c'est reparti !")
                .font(.rounded(.headline, weight: .bold))
                .foregroundStyle(Theme.success)
            Spacer()
        }
        .padding(.horizontal, 14)
        .frame(maxHeight: .infinity)
        .background(Theme.success.opacity(0.14), in: RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous))
    }

    private var idle: some View {
        HStack(spacing: 10) {
            Image(systemName: "timer")
                .foregroundStyle(Theme.textSecondary)
            Text("Repos \(restDuration.label)")
                .font(.rounded(.subheadline, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Text("Démarre à la validation")
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)
        }
        .padding(.horizontal, 14)
        .frame(maxHeight: .infinity)
        .background(Theme.surfaceElevated.opacity(0.6), in: RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous))
    }
}
