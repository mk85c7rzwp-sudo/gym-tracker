import SwiftUI
import SwiftData
import GymCore

/// Formulaire d'exercice : tout se fait avec des puces, sauf le nom.
struct ExerciseEditorView: View {
    @State private var viewModel: ExerciseEditorViewModel
    var onSaved: ((Exercise) -> Void)?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \MuscleGroup.sortOrder) private var muscles: [MuscleGroup]
    @FocusState private var isNameFocused: Bool
    @State private var isConfirmingArchive = false

    init(exercise: Exercise? = nil, suggestedMuscle: MuscleGroup? = nil, onSaved: ((Exercise) -> Void)? = nil) {
        _viewModel = State(initialValue: ExerciseEditorViewModel(exercise: exercise, suggestedMuscle: suggestedMuscle))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    section("Nom") {
                        TextField("Ex. Développé couché", text: $viewModel.name)
                            .font(.rounded(.title3, weight: .semibold))
                            .textInputAutocapitalization(.sentences)
                            .submitLabel(.done)
                            .focused($isNameFocused)
                            .padding(14)
                            .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous))
                    }

                    section("Muscle principal") {
                        FlowLayout(spacing: 8) {
                            ForEach(muscles) { muscle in
                                Chip(title: muscle.name, isSelected: viewModel.primaryMuscleID == muscle.id) {
                                    viewModel.togglePrimary(muscle)
                                }
                            }
                        }
                    }

                    section("Muscles secondaires", footnote: "Facultatif") {
                        FlowLayout(spacing: 8) {
                            ForEach(muscles.filter { $0.id != viewModel.primaryMuscleID }) { muscle in
                                Chip(title: muscle.name, isSelected: viewModel.secondaryMuscleIDs.contains(muscle.id)) {
                                    viewModel.toggleSecondary(muscle)
                                }
                            }
                        }
                    }

                    section("Temps de repos") {
                        FlowLayout(spacing: 8) {
                            ForEach(RestDuration.allCases) { duration in
                                Chip(title: duration.label, isSelected: viewModel.restDuration == duration) {
                                    viewModel.restDuration = duration
                                }
                            }
                        }
                    }

                    section("Incrément de charge") {
                        FlowLayout(spacing: 8) {
                            ForEach(WeightIncrement.presets, id: \.self) { increment in
                                Chip(title: WeightFormatter.withUnit(increment), isSelected: viewModel.weightIncrement == increment) {
                                    viewModel.weightIncrement = increment
                                }
                            }
                        }
                    }

                    section("Notes", footnote: "Facultatif") {
                        TextField("Réglages machine, prise, tempo…", text: $viewModel.notes, axis: .vertical)
                            .lineLimit(2...5)
                            .padding(14)
                            .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous))
                    }

                    if viewModel.isEditing {
                        Button(role: .destructive) {
                            isConfirmingArchive = true
                        } label: {
                            Label("Archiver l'exercice", systemImage: "archivebox")
                        }
                        .buttonStyle(SecondaryButtonStyle(height: 52, foreground: Theme.danger))
                    }
                }
                .padding(Theme.Metrics.horizontalPadding)
            }
            .scrollDismissesKeyboard(.immediately)
            .appBackground()
            .navigationTitle(viewModel.isEditing ? "Modifier" : "Nouvel exercice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        if let exercise = viewModel.save(in: context, muscles: muscles) {
                            Haptics.success()
                            onSaved?(exercise)
                            dismiss()
                        }
                    }
                    .fontWeight(.bold)
                    .disabled(!viewModel.canSave)
                }
            }
            .confirmationDialog("Archiver cet exercice ?", isPresented: $isConfirmingArchive, titleVisibility: .visible) {
                Button("Archiver", role: .destructive) {
                    viewModel.exercise?.isArchived = true
                    try? context.save()
                    dismiss()
                }
            } message: {
                Text("Il n'apparaîtra plus dans la liste. Son historique et ses statistiques sont conservés.")
            }
            .onAppear {
                if !viewModel.isEditing { isNameFocused = true }
            }
        }
    }

    private func section<Content: View>(_ title: String, footnote: String? = nil, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.rounded(.subheadline, weight: .bold))
                    .foregroundStyle(Theme.textSecondary)
                    .textCase(.uppercase)
                if let footnote {
                    Text(footnote)
                        .font(.caption)
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            content()
        }
    }
}
