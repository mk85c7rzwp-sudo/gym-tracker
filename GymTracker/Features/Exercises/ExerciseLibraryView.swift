import SwiftUI
import SwiftData
import GymCore

/// Onglet Exercices : bibliothèque intégrée + exercices personnalisés.
struct ExerciseLibraryView: View {
    @Environment(AppServices.self) private var services
    @Query(sort: \Exercise.name) private var allExercises: [Exercise]

    @State private var filter = ExerciseFilter()
    @State private var isCreating = false
    @State private var editing: Exercise?
    @State private var pendingRemoval: Exercise?

    private var available: [Exercise] { allExercises.filter(\.isAvailable) }
    private var hiddenCount: Int { allExercises.filter { !$0.isAvailable }.count }

    private var sections: [(muscle: MuscleGroup, exercises: [Exercise])] {
        let grouped = Dictionary(grouping: filter.apply(available), by: \.primaryMuscle)
        return MuscleGroup.allCases.compactMap { muscle in
            guard let items = grouped[muscle], !items.isEmpty else { return nil }
            return (muscle: muscle, exercises: items)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        isCreating = true
                    } label: {
                        Label("Créer un exercice", systemImage: "plus")
                    }
                    .buttonStyle(PrimaryButtonStyle(height: 56))
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    .listRowBackground(Color.clear)

                    ExerciseFilterBar(filter: $filter)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } footer: {
                    Text("\(available.count) exercices disponibles")
                        .font(.caption)
                        .foregroundStyle(Theme.textTertiary)
                }

                ForEach(sections, id: \.muscle) { section in
                    Section(section.muscle.name) {
                        ForEach(section.exercises) { row(for: $0) }
                    }
                }

                if sections.isEmpty {
                    ContentUnavailableView.search(text: filter.query)
                        .listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
            .appBackground()
            .searchable(text: $filter.query, prompt: "Nom, alias anglais…")
            .navigationTitle("Exercices")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink {
                        HiddenExercisesView()
                    } label: {
                        Label("Masqués et archivés (\(hiddenCount))", systemImage: "eye.slash")
                    }
                    .disabled(hiddenCount == 0)
                }
            }
            .sheet(isPresented: $isCreating) {
                ExerciseEditorView(suggestedMuscle: filter.muscle)
            }
            .sheet(item: $editing) { exercise in
                ExerciseEditorView(exercise: exercise)
            }
            .confirmationDialog(
                "Supprimer cet exercice ?",
                isPresented: Binding(get: { pendingRemoval != nil }, set: { if !$0 { pendingRemoval = nil } }),
                titleVisibility: .visible,
                presenting: pendingRemoval
            ) { exercise in
                let outcome = services.library.removalOutcome(for: exercise)
                Button(outcome == .archived ? "Archiver" : "Supprimer définitivement", role: .destructive) {
                    services.library.remove(exercise)
                    Haptics.warning()
                }
            } message: { exercise in
                Text(services.library.removalOutcome(for: exercise) == .archived
                     ? "Cet exercice figure dans ton historique : il sera archivé et tes séances passées resteront intactes."
                     : "Cet exercice n'a jamais été utilisé. Il sera supprimé définitivement.")
            }
        }
    }

    private func row(for exercise: Exercise) -> some View {
        Button {
            editing = exercise
        } label: {
            ExerciseRowLabel(exercise: exercise)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(Theme.surface)
        .swipeActions(edge: .trailing) {
            if !exercise.isBuiltIn {
                Button("Supprimer", systemImage: "trash") {
                    pendingRemoval = exercise
                }
                .tint(Theme.danger)
            }
            Button("Masquer", systemImage: "eye.slash") {
                services.library.setHidden(exercise, true)
                Haptics.tap()
            }
            .tint(.orange)
        }
        .swipeActions(edge: .leading) {
            Button("Dupliquer", systemImage: "plus.square.on.square") {
                editing = services.library.duplicate(exercise)
            }
            .tint(Theme.accent)
        }
    }
}

/// Exercices masqués (intégrés ou personnalisés) et archivés (personnalisés présents dans l'historique).
struct HiddenExercisesView: View {
    @Environment(AppServices.self) private var services
    @Query(filter: #Predicate<Exercise> { $0.isHidden || $0.isArchived }, sort: \Exercise.name)
    private var exercises: [Exercise]

    var body: some View {
        List {
            let hidden = exercises.filter { $0.isHidden && !$0.isArchived }
            let archived = exercises.filter(\.isArchived)
            if !hidden.isEmpty {
                Section("Masqués") {
                    ForEach(hidden) { exercise in
                        row(exercise, actionTitle: "Afficher") { services.library.setHidden(exercise, false) }
                    }
                }
            }
            if !archived.isEmpty {
                Section {
                    ForEach(archived) { exercise in
                        row(exercise, actionTitle: "Restaurer") { services.library.unarchive(exercise) }
                    }
                } header: {
                    Text("Archivés")
                } footer: {
                    Text("Exercices personnalisés supprimés mais conservés car présents dans ton historique.")
                }
            }
            if exercises.isEmpty {
                ContentUnavailableView("Aucun exercice masqué", systemImage: "eye")
                    .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .appBackground()
        .navigationTitle("Masqués et archivés")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ exercise: Exercise, actionTitle: String, action: @escaping () -> Void) -> some View {
        HStack {
            ExerciseRowLabel(exercise: exercise)
            Spacer()
            Button(actionTitle) {
                action()
                Haptics.tap()
            }
            .font(.rounded(.subheadline, weight: .semibold))
            .buttonStyle(.bordered)
        }
        .frame(minHeight: 48)
        .listRowBackground(Theme.surface)
    }
}
