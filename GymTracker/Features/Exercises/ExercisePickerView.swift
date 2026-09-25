import SwiftUI
import SwiftData

/// Choix d'un exercice pendant la séance : filtres par muscle, récents en premier, aucun clavier requis.
struct ExercisePickerView: View {
    var alreadyInSession: Set<UUID> = []
    let onSelect: (Exercise) -> Void

    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Exercise> { !$0.isArchived }, sort: \Exercise.name) private var exercises: [Exercise]
    @Query(sort: \MuscleGroup.sortOrder) private var muscles: [MuscleGroup]

    @State private var muscleFilter: UUID?
    @State private var searchText = ""
    @State private var isCreating = false

    private var filtered: [Exercise] {
        exercises.filter { exercise in
            let matchesMuscle = muscleFilter == nil
                || exercise.primaryMuscle?.id == muscleFilter
                || exercise.secondaryMuscles.contains { $0.id == muscleFilter }
            let matchesSearch = searchText.isEmpty || exercise.name.localizedStandardContains(searchText)
            return matchesMuscle && matchesSearch
        }
    }

    private var recents: [Exercise] {
        guard muscleFilter == nil, searchText.isEmpty else { return [] }
        return exercises
            .compactMap { exercise in exercise.lastPerformedAt.map { (exercise, $0) } }
            .sorted { $0.1 > $1.1 }
            .prefix(5)
            .map(\.0)
    }

    private var groupedByMuscle: [(title: String, exercises: [Exercise])] {
        let groups = Dictionary(grouping: filtered) { $0.primaryMuscle?.id }
        var result: [(title: String, exercises: [Exercise])] = muscles.compactMap { muscle in
            guard let items = groups[muscle.id], !items.isEmpty else { return nil }
            return (title: muscle.name, exercises: items)
        }
        if let orphans = groups[Optional<UUID>.none], !orphans.isEmpty {
            result.append((title: "Autres", exercises: orphans))
        }
        return result
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ScrollView(.horizontal) {
                        HStack(spacing: 8) {
                            Chip(title: "Tous", isSelected: muscleFilter == nil) { muscleFilter = nil }
                            ForEach(muscles) { muscle in
                                Chip(title: muscle.name, isSelected: muscleFilter == muscle.id) {
                                    muscleFilter = muscleFilter == muscle.id ? nil : muscle.id
                                }
                            }
                        }
                        .padding(.horizontal, Theme.Metrics.horizontalPadding)
                    }
                    .scrollIndicators(.hidden)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                Section {
                    Button {
                        isCreating = true
                    } label: {
                        Label("Nouvel exercice", systemImage: "plus.circle.fill")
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

                ForEach(groupedByMuscle, id: \.title) { group in
                    Section(group.title) {
                        ForEach(group.exercises) { row(for: $0) }
                    }
                }

                if exercises.isEmpty {
                    Section {
                        ContentUnavailableView(
                            "Aucun exercice",
                            systemImage: "dumbbell",
                            description: Text("Crée ton premier exercice : il sera disponible pour toutes tes séances.")
                        )
                        .listRowBackground(Color.clear)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .appBackground()
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Rechercher")
            .navigationTitle("Ajouter un exercice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
            .sheet(isPresented: $isCreating) {
                ExerciseEditorView(suggestedMuscle: muscles.first { $0.id == muscleFilter }) { exercise in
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
                VStack(alignment: .leading, spacing: 3) {
                    Text(exercise.name)
                        .font(.rounded(.body, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    if let last = exercise.lastPerformedAt {
                        Text("Dernière fois : \(last.formatted(.dateTime.day().month(.abbreviated)))")
                            .font(.caption)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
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
