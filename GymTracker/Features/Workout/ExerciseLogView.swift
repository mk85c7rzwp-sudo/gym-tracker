import SwiftUI
import GymCore

/// Écran d'un exercice pendant la séance.
/// Haut : infos + dernière performance + séries. Bas (zone du pouce) : chrono et saisie.
struct ExerciseLogView: View {
    let entry: WorkoutExercise
    let viewModel: ActiveWorkoutViewModel

    @State private var editMode: EditMode = .inactive
    @State private var editingSet: ExerciseSet?

    var body: some View {
        List {
            Section {
                header
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if let last = viewModel.lastPerformance {
                Section {
                    LastPerformanceCard(performance: last)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
            }

            Section {
                if entry.orderedSets.isEmpty {
                    Text("Aucune série pour l'instant.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textTertiary)
                        .listRowBackground(Color.clear)
                }
                ForEach(Array(entry.orderedSets.enumerated()), id: \.element.id) { index, set in
                    SetRow(number: index + 1, set: set, isNext: set.id == entry.orderedSets.first(where: { !$0.isCompleted })?.id)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard !editMode.isEditing else { return }
                            Haptics.tap()
                            editingSet = set
                        }
                        .listRowBackground(Theme.surface)
                }
                .onDelete { offsets in
                    let sets = entry.orderedSets
                    offsets.map { sets[$0] }.forEach(viewModel.deleteSet)
                }
                .onMove { source, destination in
                    viewModel.moveSets(in: entry, from: source, to: destination)
                }
            } header: {
                HStack {
                    Text("Séries")
                        .font(.rounded(.subheadline, weight: .bold))
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    if entry.orderedSets.count > 1 {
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
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.editMode, $editMode)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            WorkoutControlPanel(viewModel: viewModel)
        }
        .sheet(item: $editingSet) { set in
            SetEditorSheet(
                title: "Série \((entry.orderedSets.firstIndex { $0.id == set.id } ?? 0) + 1)",
                tracking: entry.tracking,
                reps: set.reps,
                weight: set.weight,
                durationSeconds: set.durationSeconds,
                weightStep: entry.exercise?.weightIncrement ?? WeightIncrement.default,
                durationStep: SetValueRules.durationStep(for: entry.movement),
                onSave: { reps, weight, duration in
                    viewModel.updateSet(set, reps: reps, weight: weight, durationSeconds: duration)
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
            if entry.exercise?.isUnilateral == true {
                Label("Unilatéral : reps par côté", systemImage: "arrow.left.and.right")
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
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

/// Ligne « Série 1 | 8 reps | 80 kg ».
struct SetRow: View {
    let number: Int
    let set: ExerciseSet
    var isNext: Bool = false

    var body: some View {
        let components = set.displayComponents
        HStack(spacing: 12) {
            Image(systemName: set.isCompleted ? "checkmark.circle.fill" : (isNext ? "circle.dotted.circle" : "circle.dashed"))
                .font(.title3)
                .foregroundStyle(set.isCompleted ? Theme.success : (isNext ? Theme.accentBright : Theme.textTertiary))
                .symbolEffect(.bounce, value: set.isCompleted)
            Text("Série \(number)")
                .font(.rounded(.body, weight: .semibold))
                .foregroundStyle(set.isCompleted ? Theme.textPrimary : Theme.textSecondary)
            Spacer()
            ForEach(Array(components.enumerated()), id: \.offset) { index, component in
                if index > 0 {
                    Text("|").foregroundStyle(Theme.textTertiary)
                }
                Text(component)
                    .font(.number(17, weight: .semibold))
                    .frame(minWidth: 64, alignment: .trailing)
            }
        }
        .foregroundStyle(set.isCompleted ? Theme.textPrimary : Theme.textSecondary)
        .frame(minHeight: 48)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Série \(number), \(components.joined(separator: ", "))\(set.isCompleted ? "" : ", à faire")")
        .accessibilityHint("Touchez pour modifier")
    }
}

/// Dernière performance connue sur l'exercice.
struct LastPerformanceCard: View {
    let performance: LastPerformance

    private let columns = [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Dernière séance", systemImage: "clock.arrow.circlepath")
                    .font(.rounded(.subheadline, weight: .bold))
                    .foregroundStyle(Theme.accentBright)
                Spacer()
                Text(performance.date.formatted(.dateTime.day().month(.abbreviated).year()))
                    .font(.rounded(.subheadline, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
            Text("\(performance.sets.count) série\(performance.sets.count > 1 ? "s" : "") · \(performance.date.formatted(.relative(presentation: .named)))")
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Array(performance.sets.enumerated()), id: \.offset) { _, set in
                    Text(SetFormatter.summary(set, tracking: performance.tracking))
                        .font(.number(15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
        }
        .card(padding: 14)
    }
}

/// Modification d'une série existante, sans clavier.
struct SetEditorSheet: View {
    let title: String
    let tracking: TrackingMode
    @State var reps: Int
    @State var weight: Double
    @State var durationSeconds: Int
    let weightStep: Double
    let durationStep: Int
    let onSave: (Int, Double, Int) -> Void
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
                    onSave(reps, weight, durationSeconds)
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
        .presentationDetents([.height(tracking == .weightReps || tracking == .bodyweightReps || tracking == .weightDuration ? 380 : 300)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
    }
}

/// Steppers adaptés à ce que l'exercice enregistre (reps, charge, durée).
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
            if tracking.usesReps {
                ValueStepper(
                    value: "\(reps)",
                    unit: "reps",
                    onDecrement: { onReps(-$0) },
                    onIncrement: { onReps($0) }
                )
            }
            if tracking.usesWeight {
                ValueStepper(
                    value: WeightFormatter.string(weight),
                    unit: tracking.weightIsAddedLoad ? "kg de lest" : "kg",
                    onDecrement: { onWeight(-1, $0) },
                    onIncrement: { onWeight(1, $0) }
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
