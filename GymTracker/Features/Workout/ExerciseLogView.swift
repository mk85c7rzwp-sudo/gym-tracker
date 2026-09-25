import SwiftUI
import GymCore

/// Écran d'un exercice pendant la séance.
/// Haut : infos, repos, séries validées, série en préparation. Bas (zone du pouce) : repos et saisie.
struct ExerciseLogView: View {
    let entry: WorkoutExercise
    let viewModel: ActiveWorkoutViewModel

    @AppStorage(AppSettings.rirEnabledKey) private var rirEnabled = true
    @State private var editMode: EditMode = .inactive
    @State private var editingSet: ExerciseSet?

    var body: some View {
        List {
            Section {
                header
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section {
                ForEach(Array(entry.completedSets.enumerated()), id: \.element.id) { index, set in
                    SetRow(number: index + 1, set: set, previous: viewModel.previousSummary(rank: index + 1))
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard !editMode.isEditing else { return }
                            Haptics.tap()
                            editingSet = set
                        }
                        .listRowBackground(Theme.surface)
                }
                .onDelete { offsets in
                    let sets = entry.completedSets
                    offsets.map { sets[$0] }.forEach(viewModel.deleteSet)
                }
                .onMove { source, destination in
                    viewModel.moveSets(in: entry, from: source, to: destination)
                }

                if !editMode.isEditing {
                    GhostSetRow(
                        number: viewModel.nextSetNumber,
                        summary: viewModel.draftSummary,
                        previous: viewModel.previousSummary(rank: viewModel.nextSetNumber)
                    )
                    .listRowBackground(Theme.accentSoft)
                }
            } header: {
                HStack {
                    Text("Séries")
                        .font(.rounded(.subheadline, weight: .bold))
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    if entry.completedSets.count > 1 {
                        Button(editMode.isEditing ? "OK" : "Réordonner") {
                            Haptics.tap()
                            withAnimation { editMode = editMode.isEditing ? .inactive : .active }
                        }
                        .font(.rounded(.subheadline, weight: .semibold))
                        .foregroundStyle(Theme.accentBright)
                    }
                }
                .textCase(nil)
            }

            Section {
                Button {
                    Haptics.tap()
                    viewModel.goToNextExercise()
                } label: {
                    HStack {
                        if let next = viewModel.nextEntry {
                            Text("Exercice suivant : \(next.displayName)")
                                .lineLimit(1)
                            Spacer()
                            Image(systemName: "arrow.right")
                        } else {
                            Text("Ajouter un exercice")
                            Spacer()
                            Image(systemName: "plus")
                        }
                    }
                    .font(.rounded(.headline, weight: .semibold))
                    .foregroundStyle(Theme.accentBright)
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .listRowBackground(Theme.surface)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.editMode, $editMode)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            WorkoutControlPanel(viewModel: viewModel)
        }
        .sheet(item: $editingSet) { set in
            SetEditorSheet(
                title: "Série \((entry.completedSets.firstIndex { $0.id == set.id } ?? 0) + 1)",
                tracking: entry.tracking,
                showsRIR: rirEnabled && RIR.isApplicable(tracking: entry.tracking, movement: entry.movement),
                reps: set.reps,
                weight: set.weight,
                durationSeconds: set.durationSeconds,
                rir: set.rir,
                weightStep: entry.exercise?.weightIncrement ?? WeightIncrement.default,
                durationStep: SetValueRules.durationStep(for: entry.movement),
                onSave: { reps, weight, duration, rir in
                    viewModel.updateSet(set, reps: reps, weight: weight, durationSeconds: duration, rir: rir)
                },
                onDelete: { viewModel.deleteSet(set) }
            )
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.displayName)
                .font(.rounded(.title, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            Text(entry.exercise?.musclesDescription ?? entry.primaryMuscle.name)
                .font(.rounded(.subheadline, weight: .medium))
                .foregroundStyle(Theme.accentBright)

            HStack(spacing: 8) {
                if entry.exercise != nil {
                    Menu {
                        RestDurationMenuItems(current: viewModel.currentRestDuration) { viewModel.setRestDuration($0) }
                    } label: {
                        Label("Repos \(viewModel.currentRestDuration.label)", systemImage: "timer")
                            .font(.rounded(.subheadline, weight: .semibold))
                            .padding(.horizontal, 12)
                            .frame(minHeight: 36)
                            .background(Capsule().fill(Theme.surfaceElevated))
                    }
                    .accessibilityHint("Change la durée de repos de cet exercice")
                }
                if entry.exercise?.isUnilateral == true {
                    Label("Reps par côté", systemImage: "arrow.left.and.right")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            if let last = viewModel.lastPerformance {
                LastPerformanceLine(performance: last)
            }
            if let notes = entry.exercise?.notes, !notes.isEmpty {
                Label(notes, systemImage: "note.text")
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(3)
            }
        }
        .padding(.top, 4)
    }
}

/// Série validée : « ✓ Série 1 · 8 reps | 80 kg | RIR 2 », avec la série de même rang de la dernière séance.
struct SetRow: View {
    let number: Int
    let set: ExerciseSet
    var previous: String?

    var body: some View {
        let components = set.displayComponents
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundStyle(Theme.success)
            VStack(alignment: .leading, spacing: 2) {
                Text("Série \(number)")
                    .font(.rounded(.body, weight: .semibold))
                if let previous {
                    Text("préc. \(previous)")
                        .font(.number(12, weight: .medium))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            Spacer()
            Text(components.joined(separator: "  |  "))
                .font(.number(16, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(Theme.textPrimary)
        .frame(minHeight: 48)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Série \(number) validée, \(components.joined(separator: ", "))")
        .accessibilityHint("Touchez pour modifier")
    }
}

/// Série en préparation : reflète en direct les contrôles du panneau.
struct GhostSetRow: View {
    let number: Int
    let summary: String
    var previous: String?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "circle.dotted")
                .font(.title3)
                .foregroundStyle(Theme.accentBright)
            VStack(alignment: .leading, spacing: 2) {
                Text("Série \(number) · en préparation")
                    .font(.rounded(.body, weight: .semibold))
                    .foregroundStyle(Theme.accentBright)
                if let previous {
                    Text("préc. \(previous)")
                        .font(.number(12, weight: .medium))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            Spacer()
            Text(summary)
                .font(.number(16, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .contentTransition(.numericText())
        }
        .frame(minHeight: 48)
        .accessibilityElement(children: .combine)
    }
}

/// Dernière performance sur une ligne : « 22 sept. : 80 × 8 · 80 × 8 @2 ».
struct LastPerformanceLine: View {
    let performance: LastPerformance

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: "clock.arrow.circlepath")
                .foregroundStyle(Theme.accentBright)
            Text("\(performance.date.formatted(.dateTime.day().month(.abbreviated))) :")
                .foregroundStyle(Theme.textSecondary)
            Text(performance.sets.map { SetFormatter.compact($0, tracking: performance.tracking) }.joined(separator: " · "))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(2)
        }
        .font(.number(14, weight: .medium))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Dernière séance")
    }
}

/// Modification d'une série validée, sans clavier.
struct SetEditorSheet: View {
    let title: String
    let tracking: TrackingMode
    let showsRIR: Bool
    @State var reps: Int
    @State var weight: Double
    @State var durationSeconds: Int
    @State var rir: Int?
    let weightStep: Double
    let durationStep: Int
    let onSave: (Int, Double, Int, Int?) -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss

    /// Une série sans répétition (ou sans durée) ne peut pas être enregistrée.
    private var isValid: Bool {
        !(tracking.usesReps && reps == 0) && !(tracking.usesDuration && durationSeconds == 0)
    }

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .font(.rounded(.headline, weight: .bold))
                .padding(.top, 20)
            SetValueSteppers(
                tracking: tracking,
                reps: reps,
                weight: weight,
                durationSeconds: durationSeconds,
                onReps: { reps = SetValueRules.steppingReps(reps, by: $0) },
                onWeight: { direction, multiplier in
                    weight = SetValueRules.steppingWeight(weight, step: weightStep * Double(multiplier), direction: direction)
                },
                onDuration: { direction, multiplier in
                    durationSeconds = SetValueRules.steppingDuration(durationSeconds, step: durationStep * multiplier, direction: direction)
                }
            )
            if showsRIR {
                RIRSelector(value: rir) { rir = RIR.toggled(current: rir, tapped: $0) }
            }
            HStack(spacing: 10) {
                Button(role: .destructive) {
                    onDelete()
                    dismiss()
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(SecondaryButtonStyle(foreground: Theme.danger))
                .frame(width: 90)
                .accessibilityLabel("Supprimer la série")

                Button {
                    onSave(reps, weight, durationSeconds, showsRIR ? rir : nil)
                    Haptics.success()
                    dismiss()
                } label: {
                    Label("Enregistrer", systemImage: "checkmark")
                }
                .buttonStyle(PrimaryButtonStyle(color: isValid ? Theme.accent : Theme.surfaceElevated))
                .disabled(!isValid)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Metrics.horizontalPadding)
        .presentationDetents([.height(sheetHeight)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
    }

    private var sheetHeight: CGFloat {
        let rows = [tracking.usesReps, tracking.usesWeight, tracking.usesDuration].filter { $0 }.count
        return 180 + CGFloat(rows) * 70 + (showsRIR ? 54 : 0)
    }
}

/// Contrôles adaptés à ce que l'exercice enregistre (charge, reps, durée).
struct SetValueSteppers: View {
    let tracking: TrackingMode
    let reps: Int
    let weight: Double
    let durationSeconds: Int
    /// Delta signé de répétitions (direction × multiplicateur).
    let onReps: (Int) -> Void
    /// (direction, multiplicateur)
    let onWeight: (Int, Int) -> Void
    /// (direction, multiplicateur)
    let onDuration: (Int, Int) -> Void

    var body: some View {
        VStack(spacing: 10) {
            if tracking.usesWeight {
                ValueStepper(
                    value: WeightFormatter.string(weight),
                    unit: tracking.weightIsAddedLoad ? "kg de lest" : "kg",
                    onDecrement: { onWeight(-1, $0) },
                    onIncrement: { onWeight(1, $0) }
                )
            }
            if tracking.usesReps {
                ValueStepper(
                    value: "\(reps)",
                    unit: "reps",
                    onDecrement: { onReps(-$0) },
                    onIncrement: { onReps($0) }
                )
            }
            if tracking.usesDuration {
                ValueStepper(
                    value: DurationFormatter.clock(TimeInterval(durationSeconds)),
                    unit: "durée",
                    onDecrement: { onDuration(-1, $0) },
                    onIncrement: { onDuration(1, $0) }
                )
            }
        }
    }
}
