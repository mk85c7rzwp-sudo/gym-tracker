import SwiftUI
import GymCore

/// Critères de filtrage de la bibliothèque (sélecteur et onglet Exercices).
struct ExerciseFilter: Equatable {
    var query = ""
    var muscle: MuscleGroup?
    var equipment: Equipment?
    var movement: MovementPattern?

    var hasRefinements: Bool { equipment != nil || movement != nil }
    var isEmpty: Bool { query.isEmpty && muscle == nil && !hasRefinements }

    func matches(_ exercise: Exercise) -> Bool {
        if let muscle, exercise.primaryMuscle != muscle, !exercise.secondaryMuscles.contains(muscle) { return false }
        if let equipment, exercise.equipment != equipment { return false }
        if let movement, exercise.movement != movement { return false }
        return query.isEmpty || exercise.matchesSearch(query)
    }

    /// Exercices filtrés ; avec une recherche, les noms qui commencent par la requête passent en premier.
    func apply(_ exercises: [Exercise]) -> [Exercise] {
        let filtered = exercises.filter(matches)
        guard !query.isEmpty else { return filtered }
        return filtered.sorted {
            let lhs = ExerciseSearch.rank(query: query, name: $0.name)
            let rhs = ExerciseSearch.rank(query: query, name: $1.name)
            return lhs == rhs ? $0.name.localizedStandardCompare($1.name) == .orderedAscending : lhs < rhs
        }
    }
}

/// Puces de groupes musculaires + menu équipement / catégorie.
struct ExerciseFilterBar: View {
    @Binding var filter: ExerciseFilter

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                Menu {
                    Picker("Équipement", selection: $filter.equipment) {
                        Text("Tout équipement").tag(Equipment?.none)
                        ForEach(Equipment.allCases) { Text($0.name).tag(Optional($0)) }
                    }
                    Picker("Catégorie", selection: $filter.movement) {
                        Text("Toute catégorie").tag(MovementPattern?.none)
                        ForEach(MovementPattern.allCases) { Text($0.name).tag(Optional($0)) }
                    }
                    if filter.hasRefinements {
                        Button("Réinitialiser les filtres", systemImage: "xmark.circle") {
                            filter.equipment = nil
                            filter.movement = nil
                        }
                    }
                } label: {
                    Image(systemName: filter.hasRefinements ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(filter.hasRefinements ? Theme.accentBright : Theme.textSecondary)
                        .frame(width: 44, height: 40)
                }
                .accessibilityLabel("Filtrer par équipement ou catégorie")

                Chip(title: "Tous", isSelected: filter.muscle == nil) { filter.muscle = nil }
                ForEach(MuscleGroup.allCases) { muscle in
                    Chip(title: muscle.name, isSelected: filter.muscle == muscle) {
                        filter.muscle = filter.muscle == muscle ? nil : muscle
                    }
                }
            }
            .padding(.horizontal, Theme.Metrics.horizontalPadding)
        }
        .scrollIndicators(.hidden)
    }
}

/// Ligne d'exercice commune au sélecteur et à la bibliothèque.
struct ExerciseRowLabel: View {
    let exercise: Exercise
    var showsLastPerformed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text(exercise.name)
                    .font(.rounded(.body, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                if !exercise.isBuiltIn {
                    Badge(text: "Perso", color: Theme.accentBright)
                } else if exercise.isCustomized {
                    Badge(text: "Modifié", color: Theme.record)
                }
            }
            HStack(spacing: 6) {
                Text(exercise.equipment.name)
                if showsLastPerformed, let last = exercise.lastPerformedAt {
                    Text("·")
                    Text("Dernière fois \(last.formatted(.dateTime.day().month(.abbreviated)))")
                } else {
                    Text("·")
                    Text(exercise.primaryMuscle.name)
                }
            }
            .font(.caption)
            .foregroundStyle(Theme.textSecondary)
            .lineLimit(1)
        }
    }
}

struct Badge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.rounded(.caption2, weight: .bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .foregroundStyle(color)
            .background(Capsule().fill(color.opacity(0.16)))
    }
}
