# GymTracker — Architecture

Application iPhone native de suivi de musculation, pensée pour être utilisée **pendant la séance** :
une main, gros boutons, quasiment aucun clavier, feedback haptique systématique.

Périmètre V1 : iPhone uniquement, 100 % local (SwiftData sur l'appareil), sans compte, sans serveur,
sans synchronisation cloud.

---

## 1. Architecture générale

```
┌────────────────────────────── App iOS (GymTracker) ──────────────────────────────┐
│                                                                                   │
│  Views (SwiftUI) ──binding──▶ ViewModels (@Observable, @MainActor)                │
│      │                          ActiveWorkoutViewModel, ExerciseEditorViewModel,  │
│      │ @Query (listes)          StatsViewModel                                    │
│      ▼                               │                                            │
│  SwiftData ◀──────────────── Services                                             │
│  (stockage local)            ├─ WorkoutService          séances, exercices, séries│
│                              ├─ PersonalRecordService   records                   │
│                              ├─ ExerciseLibrarySeeder   installation / MAJ biblio │
│                              ├─ ExerciseLibraryService  masquer, dupliquer, …     │
│                              ├─ RestTimerController     chrono de repos           │
│                              ├─ NotificationService     notification fin de repos │
│                              └─ Haptics                 vibrations                │
│                                      │                                            │
└──────────────────────────────────────┼────────────────────────────────────────────┘
                                       ▼
                         ┌──────────────────────────┐
                         │  GymCore (Swift Package) │  Foundation uniquement,
                         │  logique pure + catalogue│  testé avec `swift test`
                         └──────────────────────────┘
```

### Pourquoi garder GymCore

GymCore ne contient que du code sans dépendance à SwiftUI ni SwiftData : il se compile et se teste
en quelques secondes, sans simulateur. On y trouve :

| Dossier | Contenu |
|---|---|
| `Domain/` | `MuscleGroup`, `Equipment`, `MovementPattern`, `TrackingMode`, `RestDuration`, `RecordKind`, `SetSnapshot`, règles des steppers |
| `Library/` | `ExerciseDefinition`, `ExerciseCatalog` (bibliothèque intégrée), `CatalogSync` (plan de mise à jour versionné) |
| `Logic/` | records, préremplissage, titre de séance, statistiques, regroupement de l'historique, recherche, réordonnancement |
| `Timer/` | état du chrono de repos, accélération des boutons maintenus |
| `Formatting/` | poids, durées, affichage d'une série selon le mode de suivi |

### Principes

| Principe | Mise en œuvre |
|---|---|
| MVVM | Les vues ne contiennent pas de logique métier. Les listes simples lisent SwiftData via `@Query`. |
| Offline-first | Toutes les données sont dans le store SwiftData local. Aucune requête réseau. |
| Historique immuable | Une séance fige le nom, le muscle principal, la catégorie et le mode de suivi de chaque exercice au moment où il est ajouté. Renommer, modifier, masquer, archiver ou supprimer un exercice ne modifie jamais une séance passée. |
| Records dérivés | Recalculés à partir des séries à chaque validation, modification ou suppression ; seuls les records pertinents pour le mode de suivi sont gardés. |
| Chrono robuste | Basé sur une date de fin, persisté (`RestTimer`), notification locale planifiée à la fin. |

---

## 2. Modèle de données (SwiftData)

```
Exercise 1 ───< WorkoutExercise >─── 1 WorkoutSession
WorkoutExercise 1 ───< ExerciseSet
Exercise 1 ───< PersonalRecord
WorkoutSession 1 ─── 0..1 RestTimer
```

Les groupes musculaires, équipements, catégories et modes de suivi sont des **énumérations** de GymCore,
stockées sous forme d'identifiants texte stables (`"chest"`, `"dumbbell"`…). Il n'y a plus d'entité
`MuscleGroup` : la liste est fixe, et une énumération évite les relations plusieurs-à-plusieurs.

### Exercise
| Champ | Type | Note |
|---|---|---|
| id | UUID | |
| builtInID | String? | identifiant stable de la bibliothèque (`"barbell-bench-press"`), `nil` = exercice personnalisé |
| name | String | |
| aliases | [String] | noms anglais et variantes, pour la recherche |
| primaryMuscleRaw / secondaryMusclesRaw | String / [String] | `MuscleGroup` |
| equipmentRaw | String | `Equipment` |
| movementRaw | String | `MovementPattern` |
| trackingRaw | String | `TrackingMode` : charge × reps, poids du corps (+ lest), reps seules, durée, charge × durée |
| isUnilateral | Bool | |
| restSeconds | Int | 30 s → 4 min |
| weightIncrement | Double | 0,5 / 1 / 1,25 / 2 / 2,5 / 4 / 5 kg |
| instructions | String | consignes de la bibliothèque |
| notes | String | notes personnelles (jamais écrasées par une mise à jour) |
| isCustomized | Bool | exercice intégré modifié par l'utilisateur |
| isHidden | Bool | masqué (réversible) |
| isArchived | Bool | exercice personnalisé supprimé mais présent dans l'historique |
| entries | [WorkoutExercise] | `.nullify` |
| personalRecords | [PersonalRecord] | `.cascade` |

### WorkoutSession
`id`, `title`, `isTitleCustom`, `startedAt`, `endedAt` (`nil` = en cours), `notes`, `currentEntryID`,
`entries` (`.cascade`), `restTimer` (`.cascade`). Le titre est généré à la fin (« Pectoraux & Triceps »),
sans tenir compte du cardio et de la mobilité.

### WorkoutExercise
`id`, `order`, instantanés `exerciseName`, `primaryMuscleRaw`, `movementRaw`, `trackingRaw`,
`session`, `exercise` (peut devenir `nil`), `sets` (`.cascade`).

### ExerciseSet
`id`, `order`, `reps`, `weight` (kg, lest pour le poids du corps), `durationSeconds`, `isCompleted`
(`false` = série planifiée), `completedAt`, `entry`.

### RestTimer
`durationSeconds`, `startedAt`, `endsAt`, `pausedRemaining`, `exerciseName`, `session`.

### PersonalRecord
`kindRaw` (charge max, 1RM estimé, volume par série, reps max, durée max), `value`, `reps`, `weight`,
`achievedAt`, `exercise`.

---

## 3. Bibliothèque d'exercices

281 exercices intégrés, liste complète dans [`EXERCISE_LIBRARY.md`](EXERCISE_LIBRARY.md).
Ils couvrent les 19 groupes (dont cou, corps entier et cardio), les 15 équipements et les 15 catégories
de mouvement, avec les variantes d'inclinaison, de prise, de position et d'équipement.

### Installation et mises à jour (`ExerciseLibrarySeeder` + `CatalogSync`)

1. Au lancement, les exercices intégrés présents en base sont indexés par `builtInID`.
2. Toute définition absente est insérée (premier lancement ou nouvel exercice d'une mise à jour).
3. Si `ExerciseCatalog.version` est supérieure à la version enregistrée, les exercices **non personnalisés**
   reçoivent les nouvelles valeurs d'origine. Les exercices personnalisés, les notes et les états
   masqué/archivé ne sont jamais touchés.
4. Rien n'est jamais supprimé. La reconnaissance par identifiant, jamais par nom, empêche les doublons,
   même si la version enregistrée est perdue.

Règles pour faire évoluer la bibliothèque : ne jamais changer ni réutiliser un identifiant publié,
ne jamais retirer une définition, incrémenter `ExerciseCatalog.version` à chaque modification.

### Actions possibles

| | Exercice intégré | Exercice personnalisé |
|---|---|---|
| Modifier | oui, identifiant conservé, marqué « Modifié » | oui |
| Restaurer les valeurs d'origine | oui | — |
| Dupliquer | oui (la copie est personnalisée) | oui |
| Masquer | oui | oui |
| Supprimer | non : masqué à la place | supprimé s'il n'a jamais été utilisé, archivé sinon |

---

## 4. Wireframes

### Onglet Séance — séance en cours
```
┌─────────────────────────────┐
│ ⏱ 00:34:12        Terminer  │
│ [Dév. couché]•[Dips]•[＋]    │
├─────────────────────────────┤
│ Développé couché (barre)    │
│ Pectoraux · Triceps, Épaules│
│ ┌ Dernière séance · 22 sept ┐│
│ │ 8 reps × 80 kg  7 × 80 kg ││
│ └───────────────────────────┘│
│ ✓ Série 1 │ 8 reps │ 80 kg  │
│ ○ Série 2 │ 8 reps │ 80 kg  │
├─────────────────────────────┤
│ REPOS 1:24 ▓▓▓░░  −15 +15 ⏭ │
│  [−]    8 reps     [＋]      │   ← steppers adaptés au mode de suivi
│  [−]    80 kg      [＋]      │     (reps / charge / lest / durée)
│ [＋ Série] [✓ Valider série 3]│
│ [    Exercice suivant  →    ]│
└─────────────────────────────┘
```

### Onglet Exercices
```
┌─────────────────────────────┐
│ Exercices          👁 masqués│
│ [ 🔍 Nom, alias anglais… ]   │
│ [      ＋ CRÉER UN EXERCICE ]│
│ (⚙)(Tous)(Pecs)(Dos)(Épaules)│  ← ⚙ = équipement / catégorie
│ Pectoraux                   │
│  Développé couché (barre)   │
│  Barre · Pectoraux          │
│  Écarté poulie  [Perso]     │
│  Pec deck       [Modifié]   │
└─────────────────────────────┘
swipe gauche : Masquer / Supprimer · swipe droite : Dupliquer
```

### Fiche exercice
```
Nom            [____________]
Muscle princ.  (Pecs)(Dos)(Épaules)…
Secondaires    (Triceps✓)(Épaules✓)…
Équipement     (Barre)(Haltères✓)(Poulie)…
Catégorie      (Poussée horiz.✓)(Tirage vert.)…
Exécution      (Bilatéral✓)(Unilatéral)
Suivi          (Charge et reps✓)(Poids du corps)(Durée)…
Repos          (1 min 30)(2 min✓)…
Incrément      (2 kg✓)(2,5 kg)…
Notes          [____________]
[Restaurer les valeurs d'origine] [Dupliquer] [Masquer] [Supprimer]
```

Historique et statistiques : voir les écrans existants (liste par mois, détail de séance, courbes par
exercice selon le mode de suivi, volume par séance).

---

## 5. Structure des dossiers

```
gym-tracker/
├── project.yml                    # XcodeGen → GymTracker.xcodeproj
├── scripts/
│   ├── bootstrap.sh               # tests GymCore + génération du projet
│   └── generate_library_doc.py    # régénère docs/EXERCISE_LIBRARY.md
├── docs/
├── Packages/GymCore/
│   ├── Sources/GymCore/{Domain,Library,Logic,Timer,Formatting}
│   └── Tests/GymCoreTests/
├── GymTracker/
│   ├── App/                       # point d'entrée, AppServices, AppDelegate, aperçus
│   ├── Models/                    # modèles SwiftData
│   ├── Services/
│   ├── DesignSystem/
│   ├── Features/{Workout,Exercises,History,Stats}
│   └── Resources/
└── GymTrackerTests/               # tests SwiftData (store en mémoire)
```

---

## 6. Plan de développement

| Étape | Contenu | État |
|---|---|---|
| 1 | GymCore : domaine, calculs, chrono, formats + tests | fait, tests exécutés |
| 2 | Modèles SwiftData, services, ViewModels | fait, typés hors Xcode |
| 3 | Design system, écrans séance, historique, statistiques | fait, non compilé |
| 4 | Bibliothèque de 281 exercices, seed versionné, gestion des exercices | fait |
| 5 | **Première compilation dans Xcode, tests SwiftData, essais sur iPhone** | à faire |
| 6 | Icône, écran d'accueil, réglages (unité kg/lb, haptics), Live Activity du chrono | à faire |
| 7 | Schéma SwiftData versionné (`VersionedSchema`) avant la première publication | à faire |
