import SwiftUI
import SwiftData
import GymCore

/// Onglet Exercices : bibliothèque personnelle.
struct ExerciseLibraryView: View {
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Exercise> { !$0.isArchived }, sort: \Exercise.name) private var exercises: [Exercise]
    @Query(filter: #Predicate<Exercise> { $0.isArchived }, sort: \Exercise.name) private var archived: [Exercise]
    @Query(sort: \MuscleGroup.sortOrder) private var muscles: [MuscleGroup]

    @State private var isCreating = false
    @State private var editing: Exercise?
    @State private var searchText = ""

    private var filtered: [Exercise] {
        searchText.isEmpty ? exercises : exercises.filter { $0.name.localizedStandardContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List {
                if exercises.isEmpty {
                    ContentUnavailableView {
                        Label("Ta bibliothèque est vide", systemImage: "dumbbell")
                    } description: {
                        Text("Ajoute tes exercices au fil de tes séances.")
                    } actions: {
                        Button("Créer un exercice") { isCreating = true }
                            .buttonStyle(.borderedProminent)
                    }
                    .listRowBackground(Color.clear)
                }

                ForEach(muscles) { muscle in
                    let items = filtered.filter { $0.primaryMuscle?.id == muscle.id }
                    if !items.isEmpty {
                        Section(muscle.name) {
                            ForEach(items) { row(for: $0) }
                        }
                    }
                }

                let orphans = filtered.filter { $0.primaryMuscle == nil }
                if !orphans.isEmpty {
                    Section("Autres") {
                        ForEach(orphans) { row(for: $0) }
                    }
                }

                if !archived.isEmpty {
                    Section("Archivés") {
                        ForEach(archived) { exercise in
                            HStack {
                                Text(exercise.name).foregroundStyle(Theme.textSecondary)
                                Spacer()
                                Button("Restaurer") {
                                    exercise.isArchived = false
                                    try? context.save()
                                    Haptics.tap()
                                }
                                .font(.rounded(.subheadline, weight: .semibold))
                            }
                            .listRowBackground(Theme.surface)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .appBackground()
            .searchable(text: $searchText, prompt: "Rechercher")
            .navigationTitle("Exercices")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isCreating = true
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.bold)
                    }
                    .accessibilityLabel("Nouvel exercice")
                }
            }
            .sheet(isPresented: $isCreating) {
                ExerciseEditorView()
            }
            .sheet(item: $editing) { exercise in
                ExerciseEditorView(exercise: exercise)
            }
        }
    }

    private func row(for exercise: Exercise) -> some View {
        Button {
            editing = exercise
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(exercise.name)
                    .font(.rounded(.body, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                HStack(spacing: 10) {
                    Label(exercise.restDuration.label, systemImage: "timer")
                    Label("±\(WeightFormatter.withUnit(exercise.weightIncrement))", systemImage: "plusminus")
                    if let record = exercise.record(.maxWeight) {
                        Label(WeightFormatter.withUnit(record.value), systemImage: "trophy")
                    }
                }
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)
                .labelStyle(.titleAndIcon)
            }
            .frame(minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(Theme.surface)
        .swipeActions {
            Button("Archiver", systemImage: "archivebox") {
                exercise.isArchived = true
                try? context.save()
            }
            .tint(.orange)
        }
    }
}
