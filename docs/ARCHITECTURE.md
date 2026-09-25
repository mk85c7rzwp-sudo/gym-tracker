# GymTracker — Architecture

Application iPhone native de suivi de musculation, pensée pour être utilisée **pendant la séance** :
une main, gros boutons, quasiment aucun clavier, feedback haptique systématique.

---

## 1. Architecture générale

```
┌──────────────────────────────── iPhone (GymTracker) ────────────────────────────────┐
│                                                                                      │
│  Views (SwiftUI)  ──binding──▶  ViewModels (@Observable, @MainActor)                 │
│       │                              │                                               │
│       │ @Query (listes simples)      ▼                                               │
│       │                       Services (logique applicative + persistance)           │
│       │                       ├─ WorkoutService         (séances, exercices, séries) │
│       │                       ├─ PersonalRecordService  (records)                    │
│       │                       ├─ RestTimerController    (chrono de repos)            │
│       │                       ├─ NotificationService    (notifications locales)      │
│       │                       ├─ HapticsService         (vibrations)                 │
│       │                       └─ PhoneConnectivityService (WatchConnectivity)        │
│       ▼                              │                                               │
│  SwiftData (ModelContainer local, offline)                                          │
│                                                                                      │
└──────────────────────────────────────┬───────────────────────────────────────────────┘
                                       │ Swift Package partagé
                              ┌────────▼─────────┐
                              │     GymCore      │  Foundation uniquement, testé
                              │ (logique pure)   │  (compile iOS / watchOS / macOS / Linux)
                              └────────▲─────────┘
                                       │
┌──────────────────────────────────────┴─────────────── Apple Watch (GymTrackerWatch) ─┐
│  WatchSessionStore (WCSession) ─▶ WorkoutWatchView (chrono, exercice, valider, suivant)│
└───────────────────────────────────────────────────────────────────────────────────────┘
```

### Principes

| Principe | Mise en œuvre |
|---|---|
| MVVM | Les vues ne contiennent pas de logique métier. `ActiveWorkoutViewModel` pilote la séance ; les autres écrans ont un VM léger ou lisent SwiftData via `@Query` pour les listes. |
| Logique pure isolée | Tout ce qui est calcul (records, 1RM estimé, volume, préremplissage, accélération des boutons, chrono, formats, titres de séance, statistiques, messages montre) est dans le package **GymCore**, sans SwiftUI ni SwiftData → testable partout, réutilisable par la montre. |
| Source de vérité unique | L'iPhone possède les données. La montre reçoit un instantané (`WatchSnapshot`) et renvoie des commandes (`WatchCommand`). Pas de base de données sur la montre en V1. |
| Offline-first | 100 % local (SwiftData sur disque). Aucune dépendance réseau. Pas de `@Attribute(.unique)` pour garder la possibilité d'une synchro CloudKit ultérieure. |
| Chrono robuste | Le chrono est basé sur des dates (`endsAt`), pas sur un compteur. Il est persisté (`RestTimer`) et survit à la mise en arrière-plan ou à la fermeture de l'app. Une notification locale est planifiée à `endsAt`. |
| Rapidité | Préremplissage des séries (dernière série de la séance, sinon série équivalente de la dernière séance), contrôles en bas de l'écran (zone du pouce), appui long accéléré, validation en un tap. |

### Flux « valider une série »

```
Tap "Valider"  → ActiveWorkoutViewModel.validateSet()
                 ├─ WorkoutService.completeSet(entry, reps, weight)     (SwiftData, save)
                 ├─ PersonalRecordService.refresh(exercise)             → nouveaux records ?
                 ├─ RestTimerController.start(exercise.restDuration)    → persistance + notification
                 ├─ HapticsService.success() / .record()
                 └─ PhoneConnectivityService.send(snapshot)             → montre à jour
```

---

## 2. Modèle de données (SwiftData)

```
MuscleGroup 1 ───< Exercise.primaryMuscle
MuscleGroup >───< Exercise.secondaryMuscles
Exercise    1 ───< WorkoutExercise >─── 1 WorkoutSession
WorkoutExercise 1 ───< ExerciseSet
Exercise    1 ───< PersonalRecord
WorkoutSession 1 ─── 0..1 RestTimer
```

`WorkoutExercise` est ajouté à la liste demandée : c'est l'entité de jointure « tel exercice dans telle séance ».
Elle porte l'ordre des exercices dans la séance, permet de faire deux fois le même exercice, et garde un
instantané du nom pour que l'historique reste lisible même si l'exercice est renommé ou archivé.

### MuscleGroup
| Champ | Type | Note |
|---|---|---|
| id | UUID | |
| name | String | « Pectoraux », « Dos »… (préchargés au 1er lancement) |
| symbolName | String | SF Symbol |
| sortOrder | Int | |
| primaryExercises | [Exercise] | inverse de `Exercise.primaryMuscle`, `.nullify` |
| secondaryExercises | [Exercise] | inverse de `Exercise.secondaryMuscles`, `.nullify` |

### Exercise
| Champ | Type | Note |
|---|---|---|
| id | UUID | |
| name | String | |
| primaryMuscle | MuscleGroup? | |
| secondaryMuscles | [MuscleGroup] | facultatif |
| restSeconds | Int | 30, 60, 90, 120, 150, 180, 210, 240 (`RestDuration`) |
| weightIncrement | Double | kg, 0.5 / 1 / 1.25 / 2 / 2.5 / 5 |
| notes | String | facultatif |
| createdAt | Date | |
| isArchived | Bool | on archive plutôt que supprimer pour préserver l'historique |
| entries | [WorkoutExercise] | `.nullify` |
| personalRecords | [PersonalRecord] | `.cascade` |

### WorkoutSession
| Champ | Type | Note |
|---|---|---|
| id | UUID | |
| title | String | généré automatiquement (« Pectoraux & Triceps ») sauf si personnalisé |
| isTitleCustom | Bool | |
| startedAt / endedAt | Date / Date? | `endedAt == nil` ⇒ séance en cours |
| notes | String | |
| currentEntryID | UUID? | exercice affiché (reprise après fermeture, montre) |
| entries | [WorkoutExercise] | `.cascade` |
| restTimer | RestTimer? | `.cascade` |
| *calculés* | | `duration`, `totalVolume`, `completedSetCount`, `totalReps`, `orderedEntries` |

### WorkoutExercise
| Champ | Type | Note |
|---|---|---|
| id | UUID | |
| order | Int | |
| exerciseName | String | instantané |
| session | WorkoutSession? | |
| exercise | Exercise? | |
| sets | [ExerciseSet] | `.cascade` |

### ExerciseSet
| Champ | Type | Note |
|---|---|---|
| id | UUID | |
| order | Int | |
| reps | Int | |
| weight | Double | kg |
| isCompleted | Bool | `false` = série planifiée via « Ajouter une série » |
| completedAt | Date? | |
| entry | WorkoutExercise? | |

### RestTimer
| Champ | Type | Note |
|---|---|---|
| id | UUID | |
| durationSeconds | Double | durée totale (ajustable ±15 s) |
| startedAt / endsAt | Date | |
| pausedRemaining | Double? | non-nil ⇒ en pause |
| exerciseName | String | pour la notification |
| session | WorkoutSession? | |

### PersonalRecord
| Champ | Type | Note |
|---|---|---|
| id | UUID | |
| kindRaw | String | `maxWeight`, `estimatedOneRepMax` (Epley), `maxSetVolume` |
| value | Double | |
| reps / weight | Int / Double | série ayant établi le record |
| achievedAt | Date | |
| exercise | Exercise? | |

Les records sont **dérivés** : recalculés à partir des séries pour un exercice à chaque validation,
modification ou suppression. Ils restent donc toujours cohérents.

---

## 3. Wireframes

### Onglet Séance — aucune séance en cours
```
┌─────────────────────────────┐
│ Séance                      │
│                             │
│  Dernière : Dos & Biceps    │
│  22 sept. · 58 min · 8,4 t  │
│                             │
│                             │
│ ┌─────────────────────────┐ │
│ │   ▶  DÉMARRER UNE SÉANCE │ │  ← bouton géant, zone du pouce
│ └─────────────────────────┘ │
├─────────────────────────────┤
│ Séance Historique Stats Exos│
└─────────────────────────────┘
```

### Séance en cours — écran d'un exercice
```
┌─────────────────────────────┐
│ ⏱ 00:34:12        Terminer  │
│ [Dév. couché]•[Dips]•[＋]    │  ← puces des exercices de la séance
├─────────────────────────────┤
│ Développé couché            │
│ Pectoraux · Triceps, Épaules│
│ ┌ Dernière séance · 22 sept ┐│
│ │ 8×80  8×80  7×80  6×80    ││
│ └───────────────────────────┘│
│ ✓ Série 1 │ 8 reps │ 80 kg  │  ← tap = modifier, swipe = supprimer
│ ✓ Série 2 │ 8 reps │ 80 kg  │     Modifier = réordonner
│ ○ Série 3 │ 8 reps │ 80 kg  │  ← planifiée
├─────────────────────────────┤
│ REPOS  1:24  ▓▓▓▓▓░░  -15 +15 ⏭│  ← chrono toujours visible
│ ┌───┐  8 reps  ┌───┐        │
│ │ − │          │ ＋ │        │  ← appui long = accélération
│ └───┘          └───┘        │
│ ┌───┐  80 kg   ┌───┐        │
│ │ − │          │ ＋ │        │
│ └───┘          └───┘        │
│ [＋ Série]  [✓ VALIDER LA SÉRIE]│
│ [      Exercice suivant  →   ]│
└─────────────────────────────┘
```

### Choix d'un exercice (sans clavier)
```
┌─────────────────────────────┐
│ Ajouter un exercice   Fermer│
│ (Tous)(Pecs)(Dos)(Épaules)… │  ← filtres par muscle
│ Récents                     │
│  Développé couché    22/09  │
│  Tractions           22/09  │
│ Pectoraux                   │
│  Développé incliné          │
│ [ ＋ Nouvel exercice ]       │
└─────────────────────────────┘
```

### Création d'exercice
```
Nom            [____________]   ← seul champ texte de l'app
Muscle princ.  (Pecs)(Dos)(Épaules)(Biceps)…      puces
Secondaires    (Triceps✓)(Épaules✓)…              puces multi
Repos          (30s)(1')(1'30)(2'✓)(2'30)(3')…    puces
Incrément      (0,5)(1)(1,25)(2)(2,5✓)(5) kg      puces
Notes          [____________]   facultatif
```

### Historique
```
Septembre 2026
  Pectoraux & Triceps          >
  jeu. 25 septembre · 1 h 04 · 9,2 t
  Dos & Biceps                 >
  lun. 22 septembre · 58 min · 8,4 t
```
Détail : durée, volume total, nb séries, nb reps, puis chaque exercice avec ses séries.

### Statistiques
```
[ Exercice | Séances ]
Développé couché ▾
Records : 90 kg · 1RM est. 102 kg · 800 kg/série
Charge max          ── courbe
Meilleure série (reps) ── courbe
1RM estimé          ── courbe
—
Séances : volume par séance (barres), séances/mois, durée moyenne
```

### Apple Watch
```
┌───────────────┐
│ Dév. couché   │
│ Série 3       │
│ 8 × 80 kg     │
│   ⏱ 1:24      │
│ [✓ Valider]   │
│ [→ Suivant]   │
└───────────────┘
```

---

## 4. Structure des dossiers

```
gym-tracker/
├── project.yml                     # XcodeGen → GymTracker.xcodeproj
├── docs/ARCHITECTURE.md
├── Packages/GymCore/               # logique pure partagée iPhone / montre
│   ├── Package.swift
│   ├── Sources/GymCore/
│   │   ├── Domain/                 # RestDuration, WeightIncrement, RecordKind, SetSnapshot
│   │   ├── Logic/                  # records, préremplissage, titres, statistiques, historique
│   │   ├── Timer/                  # RestTimerState, RepeatAccelerator
│   │   ├── Formatting/             # poids, durées
│   │   └── Watch/                  # WatchSnapshot, WatchCommand, codec
│   └── Tests/GymCoreTests/
├── GymTracker/                     # app iOS
│   ├── App/                        # point d'entrée, AppServices, AppDelegate
│   ├── Models/                     # modèles SwiftData
│   ├── Services/                   # persistance, chrono, notifications, haptics, connectivité
│   ├── DesignSystem/               # thème + composants (ValueStepper, RepeatButton…)
│   ├── Features/
│   │   ├── Workout/                # séance en cours
│   │   ├── Exercises/              # bibliothèque, création, sélection
│   │   ├── History/
│   │   └── Stats/
│   └── Resources/                  # Assets, entitlements
├── GymTrackerTests/                # tests des services SwiftData (conteneur en mémoire)
└── GymTrackerWatch/                # app watchOS
```

---

## 5. Plan de développement

| Étape | Contenu | État |
|---|---|---|
| 1 | Package GymCore : domaine, calculs, chrono, accélération, formats, messages montre + tests unitaires | fait |
| 2 | Modèles SwiftData + seed des groupes musculaires | fait |
| 3 | Services : WorkoutService, PersonalRecordService, RestTimerController, notifications, haptics + tests | fait |
| 4 | Design system : thème sombre, bleu électrique, ValueStepper à appui long accéléré, boutons, puces | fait |
| 5 | Bibliothèque d'exercices : création / édition / archivage sans clavier (hors nom) | fait |
| 6 | Séance en cours : ajout d'exercice, dernière performance, saisie rapide, chrono, séries (modifier / supprimer / réordonner), exercice suivant, terminer | fait |
| 7 | Historique + détail de séance | fait |
| 8 | Statistiques (Swift Charts) | fait |
| 9 | Apple Watch V1 via WatchConnectivity | fait |
| 10 | À faire ensuite : Live Activity / Dynamic Island pour le chrono, widgets, icône d'app, localisation EN, export CSV, synchro iCloud, HealthKit, tests UI | à faire |
