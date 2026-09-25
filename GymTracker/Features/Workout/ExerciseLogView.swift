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
                if entry.sets.isEmpty {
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
                    if entry.sets.count > 1 {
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
                reps: set.reps,
                weight: set.weight,
                weightStep: entry.exercise?.weightIncrement ?? WeightIncrement.default,
                onSave: { reps, weight in viewModel.updateSet(set, reps: reps, weight: weight) },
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
            if let muscles = entry.exercise?.musclesDescription, !muscles.isEmpty {
                Text(muscles)
                    .font(.rounded(.subheadline, weight: .medium))
                    .foregroundStyle(Theme.accentBright)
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
        HStack(spacing: 12) {
            Image(systemName: set.isCompleted ? "checkmark.circle.fill" : (isNext ? "circle.dotted.circle" : "circle.dashed"))
                .font(.title3)
                .foregroundStyle(set.isCompleted ? Theme.success : (isNext ? Theme.accentBright : Theme.textTertiary))
                .symbolEffect(.bounce, value: set.isCompleted)
            Text("Série \(number)")
                .font(.rounded(.body, weight: .semibold))
                .foregroundStyle(set.isCompleted ? Theme.textPrimary : Theme.textSecondary)
            Spacer()
            Text("\(set.reps) reps")
                .font(.number(17, weight: .semibold))
                .frame(minWidth: 70, alignment: .trailing)
            Text("|")
                .foregroundStyle(Theme.textTertiary)
            Text(WeightFormatter.withUnit(set.weight))
                .font(.number(17, weight: .semibold))
                .frame(minWidth: 76, alignment: .trailing)
        }
        .foregroundStyle(set.isCompleted ? Theme.textPrimary : Theme.textSecondary)
        .frame(minHeight: 48)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Série \(number), \(set.reps) répétitions, \(WeightFormatter.withUnit(set.weight))\(set.isCompleted ? "" : ", à faire")")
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
                    Text("\(set.reps) reps × \(WeightFormatter.withUnit(set.weight))")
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
    @State var reps: Int
    @State var weight: Double
    let weightStep: Double
    let onSave: (Int, Double) -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .font(.rounded(.headline, weight: .bold))
                .padding(.top, 20)
            ValueStepper(
                value: "\(reps)",
                unit: "reps",
                onDecrement: { reps = SetValueRules.steppingReps(reps, by: -$0) },
                onIncrement: { reps = SetValueRules.steppingReps(reps, by: $0) }
            )
            ValueStepper(
                value: WeightFormatter.string(weight),
                unit: "kg",
                onDecrement: { weight = SetValueRules.steppingWeight(weight, step: weightStep * Double($0), direction: -1) },
                onIncrement: { weight = SetValueRules.steppingWeight(weight, step: weightStep * Double($0), direction: 1) }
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
                    onSave(reps, weight)
                    Haptics.success()
                    dismiss()
                } label: {
                    Label("Enregistrer", systemImage: "checkmark")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Metrics.horizontalPadding)
        .presentationDetents([.height(380)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.background)
    }
}
