import SwiftUI
import SwiftData
import GymCore

/// Fiche d'exercice : création, modification et actions de bibliothèque.
/// Tout se règle avec des puces, sauf le nom et les notes.
struct ExerciseEditorView: View {
    @State private var viewModel: ExerciseEditorViewModel
    var onSaved: ((Exercise) -> Void)?

    @Environment(AppServices.self) private var services
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isNameFocused: Bool
    @State private var pendingAction: PendingAction?

    private enum PendingAction: Identifiable {
        case remove, restore
        var id: Self { self }
    }

    init(exercise: Exercise? = nil, suggestedMuscle: MuscleGroup? = nil, onSaved: ((Exercise) -> Void)? = nil) {
        _viewModel = State(initialValue: ExerciseEditorViewModel(exercise: exercise, suggestedMuscle: suggestedMuscle))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    nameSection
                    if let instructions = viewModel.exercise?.instructions, !instructions.isEmpty {
                        Label(instructions, systemImage: "info.circle")
                            .font(.subheadline)
                            .foregroundStyle(Theme.textSecondary)
                            .card(padding: 14)
                    }
                    musclesSections
                    classificationSections
                    trackingSections
                    notesSection
                    if viewModel.isEditing {
                        actionsSection
                    }
                }
                .padding(Theme.Metrics.horizontalPadding)
            }
            .scrollDismissesKeyboard(.immediately)
            .appBackground()
            .navigationTitle(viewModel.isEditing ? "Modifier l'exercice" : "Créer un exercice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        if let exercise = viewModel.save(in: context, library: services.library) {
                            Haptics.success()
                            onSaved?(exercise)
                            dismiss()
                        }
                    }
                    .fontWeight(.bold)
                    .disabled(!viewModel.canSave)
                }
            }
            .confirmationDialog(
                dialogTitle,
                isPresented: Binding(get: { pendingAction != nil }, set: { if !$0 { pendingAction = nil } }),
                titleVisibility: .visible,
                presenting: pendingAction
            ) { action in
                switch action {
                case .remove:
                    Button(removeButtonTitle, role: .destructive) { perform(.remove) }
                case .restore:
                    Button("Restaurer", role: .destructive) { perform(.restore) }
                }
            } message: { action in
                Text(dialogMessage(for: action))
            }
            .onAppear {
                if !viewModel.isEditing { isNameFocused = true }
            }
        }
    }

    // MARK: Sections

    private var nameSection: some View {
        section("Nom") {
            TextField("Ex. Développé couché", text: $viewModel.name)
                .font(.rounded(.title3, weight: .semibold))
                .textInputAutocapitalization(.sentences)
                .submitLabel(.done)
                .focused($isNameFocused)
                .padding(14)
                .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous))
        }
    }

    @ViewBuilder
    private var musclesSections: some View {
        section("Muscle principal") {
            FlowLayout(spacing: 8) {
                ForEach(MuscleGroup.allCases) { muscle in
                    Chip(title: muscle.name, isSelected: viewModel.primaryMuscle == muscle) {
                        viewModel.selectPrimary(muscle)
                    }
                }
            }
        }
        section("Muscles secondaires", footnote: "Facultatif") {
            FlowLayout(spacing: 8) {
                ForEach(MuscleGroup.allCases.filter { $0 != viewModel.primaryMuscle }) { muscle in
                    Chip(title: muscle.name, isSelected: viewModel.secondaryMuscles.contains(muscle)) {
                        viewModel.toggleSecondary(muscle)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var classificationSections: some View {
        section("Équipement") {
            FlowLayout(spacing: 8) {
                ForEach(Equipment.allCases) { equipment in
                    Chip(title: equipment.name, isSelected: viewModel.equipment == equipment) {
                        viewModel.selectEquipment(equipment)
                    }
                }
            }
        }
        section("Catégorie de mouvement") {
            FlowLayout(spacing: 8) {
                ForEach(MovementPattern.allCases) { movement in
                    Chip(title: movement.name, isSelected: viewModel.movement == movement) {
                        viewModel.selectMovement(movement)
                    }
                }
            }
        }
        section("Exécution") {
            HStack(spacing: 8) {
                Chip(title: "Bilatéral", isSelected: !viewModel.isUnilateral) { viewModel.isUnilateral = false }
                Chip(title: "Unilatéral", isSelected: viewModel.isUnilateral) { viewModel.isUnilateral = true }
            }
        }
    }

    @ViewBuilder
    private var trackingSections: some View {
        section("Suivi des séries") {
            FlowLayout(spacing: 8) {
                ForEach(TrackingMode.allCases) { mode in
                    Chip(title: mode.name, isSelected: viewModel.tracking == mode) {
                        viewModel.selectTracking(mode)
                    }
                }
            }
        }
        section("Temps de repos") {
            FlowLayout(spacing: 8) {
                ForEach(RestDuration.allCases) { duration in
                    Chip(title: duration.label, isSelected: viewModel.restDuration == duration) {
                        viewModel.selectRest(duration)
                    }
                }
            }
        }
        if viewModel.tracking.usesWeight {
            section(viewModel.tracking.weightIsAddedLoad ? "Incrément du lest" : "Incrément de charge") {
                FlowLayout(spacing: 8) {
                    ForEach(WeightIncrement.presets, id: \.self) { increment in
                        Chip(title: WeightFormatter.withUnit(increment), isSelected: viewModel.weightIncrement == increment) {
                            viewModel.selectIncrement(increment)
                        }
                    }
                }
            }
        }
    }

    private var notesSection: some View {
        section("Notes", footnote: "Facultatif") {
            TextField("Réglages machine, prise, tempo…", text: $viewModel.notes, axis: .vertical)
                .lineLimit(2...5)
                .padding(14)
                .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous))
        }
    }

    @ViewBuilder
    private var actionsSection: some View {
        if let exercise = viewModel.exercise {
            VStack(spacing: 10) {
                if exercise.isBuiltIn && exercise.isCustomized {
                    Button {
                        pendingAction = .restore
                    } label: {
                        Label("Restaurer les valeurs d'origine", systemImage: "arrow.uturn.backward")
                    }
                    .buttonStyle(SecondaryButtonStyle(height: 52, foreground: Theme.accentBright))
                }
                Button {
                    let copy = services.library.duplicate(exercise)
                    Haptics.success()
                    onSaved?(copy)
                    dismiss()
                } label: {
                    Label("Dupliquer", systemImage: "plus.square.on.square")
                }
                .buttonStyle(SecondaryButtonStyle(height: 52))

                if exercise.isArchived {
                    Button {
                        services.library.unarchive(exercise)
                        dismiss()
                    } label: {
                        Label("Remettre dans la bibliothèque", systemImage: "tray.and.arrow.up")
                    }
                    .buttonStyle(SecondaryButtonStyle(height: 52))
                } else {
                    Button {
                        services.library.setHidden(exercise, !exercise.isHidden)
                        Haptics.tap()
                        dismiss()
                    } label: {
                        Label(exercise.isHidden ? "Afficher dans la bibliothèque" : "Masquer",
                              systemImage: exercise.isHidden ? "eye" : "eye.slash")
                    }
                    .buttonStyle(SecondaryButtonStyle(height: 52))
                }

                if !exercise.isBuiltIn && !exercise.isArchived {
                    Button(role: .destructive) {
                        pendingAction = .remove
                    } label: {
                        Label("Supprimer", systemImage: "trash")
                    }
                    .buttonStyle(SecondaryButtonStyle(height: 52, foreground: Theme.danger))
                }
            }
            .padding(.top, 8)
        }
    }

    // MARK: Actions

    private var removeButtonTitle: String {
        guard let exercise = viewModel.exercise else { return "Supprimer" }
        return services.library.removalOutcome(for: exercise) == .archived ? "Archiver" : "Supprimer définitivement"
    }

    private var dialogTitle: String {
        pendingAction == .restore ? "Restaurer les valeurs d'origine ?" : "Supprimer cet exercice ?"
    }

    private func dialogMessage(for action: PendingAction) -> String {
        guard let exercise = viewModel.exercise else { return "" }
        switch action {
        case .restore:
            return "Nom, muscles, équipement, suivi, repos et incrément reviendront aux valeurs de la bibliothèque. Tes notes sont conservées."
        case .remove:
            return services.library.removalOutcome(for: exercise) == .archived
                ? "Cet exercice figure dans ton historique : il sera archivé et tes séances passées resteront intactes."
                : "Cet exercice n'a jamais été utilisé. Il sera supprimé définitivement."
        }
    }

    private func perform(_ action: PendingAction) {
        guard let exercise = viewModel.exercise else { return }
        switch action {
        case .restore:
            services.library.restoreDefaults(exercise)
        case .remove:
            services.library.remove(exercise)
        }
        Haptics.warning()
        dismiss()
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
