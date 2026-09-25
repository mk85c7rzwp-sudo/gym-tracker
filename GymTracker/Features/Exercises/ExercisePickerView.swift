import SwiftUI
import SwiftData
import GymCore

/// Choix d'un exercice pendant la séance : récents en premier, filtres par muscle, équipement et catégorie.
struct ExercisePickerView: View {
    var alreadyInSession: Set<UUID> = []
    let onSelect: (Exercise) -> Void

    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Exercise> { !$0.isHidden && !$0.isArchived }, sort: \Exercise.name)
    private var exercises: [Exercise]

    @State private var filter = ExerciseFilter()
    @State private var isCreating = false

    private var recents: [Exercise] {
        guard filter.isEmpty else { return [] }
        return exercises
            .compactMap { exercise in exercise.lastPerformedAt.map { (exercise, $0) } }
            .sorted { $0.1 > $1.1 }
            .prefix(8)
            .map(\.0)
    }

    private var sections: [(muscle: MuscleGroup, exercises: [Exercise])] {
        let filtered = filter.apply(exercises)
        let grouped = Dictionary(grouping: filtered, by: \.primaryMuscle)
        return MuscleGroup.allCases.compactMap { muscle in
            guard let items = grouped[muscle], !items.isEmpty else { return nil }
            return (muscle: muscle, exercises: items)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ExerciseFilterBar(filter: $filter)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section {
                    Button {
                        isCreating = true
                    } label: {
                        Label("Créer un exercice", systemImage: "plus.circle.fill")
                            .font(.rounded(.headline))
                            .foregroundStyle(Theme.accentBright)
                            .frame(minHeight: 44)
                    }
                    .listRowBackground(Theme.surface)
                }

                if !recents.isEmpty {
                    Section("Récents") {
                        ForEach(recents) { row(for: $0) }
                    }
                }

                ForEach(sections, id: \.muscle) { section in
                    Section(section.muscle.name) {
                        ForEach(section.exercises) { row(for: $0) }
                    }
                }

                if sections.isEmpty {
                    ContentUnavailableView {
                        Label("Aucun exercice trouvé", systemImage: "magnifyingglass")
                    } description: {
                        Text("Crée-le : il sera disponible pour toutes tes séances.")
                    } actions: {
                        Button("Créer un exercice") { isCreating = true }
                            .buttonStyle(.borderedProminent)
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden)
            .safeAreaInset(edge: .bottom) {
                MiniRestTimer()
            }
            .appBackground()
            .searchable(text: $filter.query, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Nom, alias anglais…")
            .navigationTitle("Ajouter un exercice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
            .sheet(isPresented: $isCreating) {
                ExerciseEditorView(suggestedMuscle: filter.muscle) { exercise in
                    // L'exercice créé est ajouté directement à la séance.
                    onSelect(exercise)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }

    private func row(for exercise: Exercise) -> some View {
        Button {
            onSelect(exercise)
        } label: {
            HStack(spacing: 12) {
                ExerciseRowLabel(exercise: exercise, showsLastPerformed: true)
                Spacer()
                if alreadyInSession.contains(exercise.id) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.success)
                        .accessibilityLabel("Déjà dans la séance")
                } else {
                    Image(systemName: "plus")
                        .font(.body.weight(.bold))
                        .foregroundStyle(Theme.accentBright)
                }
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(Theme.surface)
    }
}
