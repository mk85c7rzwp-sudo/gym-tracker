// Outil de développement : génère docs/EXERCISE_LIBRARY.md à partir de la bibliothèque réelle
// (valeurs par défaut calculées comprises). Usage : cd Packages/GymCore && swift run ExerciseLibraryDoc > ../../docs/EXERCISE_LIBRARY.md
import Foundation
import GymCore

let locale = Locale(identifier: "fr_FR")
let catalog = ExerciseCatalog.all
var lines: [String] = [
    "# Bibliothèque d'exercices intégrée",
    "",
    "Version \(ExerciseCatalog.version) · **\(catalog.count) exercices**. Fichier généré par "
        + "`swift run ExerciseLibraryDoc` (dossier `Packages/GymCore`) : ne pas modifier à la main.",
    "",
    "Colonnes : **Suivi** = ce qui est enregistré à chaque série ; **Incr.** = incrément de charge "
        + "(de lest pour « Poids du corps (+ lest) », sans objet pour les suivis sans charge) ; **U** = unilatéral.",
    "",
    "## Synthèse",
    "",
    "| Groupe musculaire principal | Exercices |",
    "|---|---|",
]
for muscle in MuscleGroup.allCases {
    lines.append("| \(muscle.name) | \(catalog.filter { $0.primaryMuscle == muscle }.count) |")
}
lines += ["", "| Équipement | Exercices |", "|---|---|"]
for equipment in Equipment.allCases {
    lines.append("| \(equipment.name) | \(catalog.filter { $0.equipment == equipment }.count) |")
}
lines += ["", "| Suivi | Exercices |", "|---|---|"]
for tracking in TrackingMode.allCases {
    lines.append("| \(tracking.name) | \(catalog.filter { $0.tracking == tracking }.count) |")
}
lines.append("")

for muscle in MuscleGroup.allCases {
    let items = catalog.filter { $0.primaryMuscle == muscle }
    guard !items.isEmpty else { continue }
    lines += [
        "## \(muscle.name) (\(items.count))",
        "",
        "| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |",
        "|---|---|---|---|---|---|---|---|---|---|",
    ]
    for d in items {
        let secondary = d.secondaryMuscles.map(\.name).joined(separator: ", ")
        let increment = d.tracking.usesWeight ? WeightFormatter.withUnit(d.weightIncrement, locale: locale) : "—"
        let cells = [
            d.name, secondary.isEmpty ? "—" : secondary, d.equipment.name, d.movement.name, d.tracking.name,
            d.restDuration.label, increment, d.isUnilateral ? "oui" : "", d.aliases.joined(separator: ", "), "`\(d.id)`",
        ]
        lines.append("| " + cells.joined(separator: " | ") + " |")
    }
    lines.append("")
}
print(lines.joined(separator: "\n"))
