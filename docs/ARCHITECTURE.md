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
│                              ├─ ScreenAwakeService      écran allumé en séance    │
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
| Chrono robuste | Démarrage manuel, basé sur une date de fin, persisté (`RestTimer`), notification locale planifiée à la fin, dépassement affiché. |
| Écran allumé | `ScreenAwakeService` + `ScreenAwakePolicy` : séance active, réglage activé, app au premier plan. |
| Reprise après fermeture | Chaque série validée est sauvegardée immédiatement. Au lancement, la séance sans `endedAt`, l'exercice affiché (`currentEntryID`) et le chrono en cours sont relus. |
| Pas de série vide | Validation et ajout de série impossibles avec 0 répétition (ou 0 s pour un exercice en durée). Les séries prévues non faites et les exercices sans série sont supprimés à la fin de la séance. |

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
`id`, `order`, `reps`, `weight` (kg, lest pour le poids du corps), `durationSeconds`, `rir` (Int?, 0…5, nil = non renseigné), `isCompleted`
(`false` = série planifiée), `completedAt`, `entry`.

### RestTimer
`durationSeconds` (avec ±15 s), `baseDurationSeconds` (durée au lancement, pour « Recommencer »), `startedAt`, `endsAt`, `pausedRemaining`, `exerciseName`, `session`.
Créé uniquement par l'action « Démarrer le repos » ; conservé pendant le dépassement.

### PersonalRecord
`kindRaw` (charge max, 1RM estimé, volume par série, reps max, durée max), `value`, `reps`, `weight`,
`achievedAt`, `exercise`.

### Règles de suppression

| Relation | Règle | Effet |
|---|---|---|
| Exercise → entries | `.nullify` | supprimer un exercice laisse les séances intactes (l'instantané garde le nom) |
| Exercise → personalRecords | `.cascade` | les records sont un cache recalculable |
| WorkoutSession → entries, restTimer | `.cascade` | uniquement lors d'une suppression explicite de séance |
| WorkoutExercise → sets | `.cascade` | |

Aucune relation ne supprime en cascade un `Exercise`. Un exercice ne peut être supprimé physiquement que
s'il est personnalisé et jamais utilisé ; sinon il est archivé (personnalisé) ou masqué (intégré).

Valeurs stockées pouvant sembler redondantes, et pourquoi elles restent cohérentes :
- instantanés de `WorkoutExercise` : volontaires, ils figent l'historique ;
- `PersonalRecord` : recalculé à chaque modification de série ;
- `Exercise.isCustomized` : recalculé à chaque enregistrement par comparaison avec la définition d'origine ;
- `WorkoutSession.currentEntryID` : si l'exercice visé n'existe plus, le dernier exercice de la séance est affiché.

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
4. Aux lancements suivants, les exercices intégrés sont relus pour vérification, mais rien n'est inséré
   ni modifié tant que la version n'a pas changé.
5. Rien n'est jamais supprimé. La reconnaissance par identifiant, jamais par nom, empêche les doublons,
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
Spécification complète du parcours : [`UX_SEANCE.md`](UX_SEANCE.md).
```
┌─────────────────────────────┐
│ ⏱ 00:34:12        Terminer  │
│ [Dév. couché]•[Dips]•[＋]    │
├─────────────────────────────┤
│ Développé couché (barre)    │
│ Pectoraux · Triceps, Épaules│
│ (⏱ Repos 3 min ▾)           │  ← durée enregistrée sur l'exercice
│ ↺ 22 sept. : 80×8 · 80×8 @2 │
│ ✓ Série 1  80 kg | 8 | RIR 2│
│   préc. 80 × 8 @2           │
│ ◌ Série 2 · en préparation  │  ← ligne fantôme, valeurs en direct
│ Exercice suivant : Dips  →  │
├─────────────────────────────┤
│ [▶ Démarrer le repos · 3 min]│  ← manuel, après validation
│  [−]    80 kg      [＋]      │
│  [−]    8 reps     [＋]      │
│ RIR [0][1][2●][3][4][5+]    │
│ [ ✓ Valider série 2         ]│  ← pleine largeur, tout en bas
│ [   80 kg × 8 · RIR 2       ]│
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
│   └── linux-check/               # vérification hors Xcode (stubs SwiftUI/SwiftData), non utilisée par l'app
├── docs/
├── Packages/GymCore/
│   ├── Sources/GymCore/{Domain,Library,Logic,Timer,Formatting}
│   ├── Sources/ExerciseLibraryDoc/   # outil : génère docs/EXERCISE_LIBRARY.md
│   └── Tests/GymCoreTests/
├── GymTracker/
│   ├── App/                       # point d'entrée, AppServices, AppDelegate, aperçus
│   ├── Models/                    # modèles SwiftData
│   ├── Services/
│   ├── DesignSystem/
│   ├── Features/{Workout,Exercises,History,Stats}
│   └── Resources/Assets.xcassets  # AppIcon (provisoire), AccentColor
└── GymTrackerTests/               # tests SwiftData (store en mémoire)
```

---

## 6. Configuration du projet (XcodeGen)

| Élément | Valeur |
|---|---|
| Cibles | `GymTracker` (application iOS) et `GymTrackerTests` (tests unitaires hébergés) |
| Appareils | iPhone uniquement (`TARGETED_DEVICE_FAMILY = 1`), portrait, thème sombre |
| Déploiement | iOS 18.0 |
| Swift | mode de langage 5, vérification de concurrence minimale |
| GymCore | package local `Packages/GymCore`, produit `GymCore` lié à l'app et aux tests |
| Ressources | `Assets.xcassets` : `AppIcon` (icône provisoire 1024 px), `AccentColor` |
| Info.plist | généré par XcodeGen (`GymTracker/Info.plist`, non versionné) |
| Entitlements | aucun : compilable avec un compte Apple gratuit |

---

## 7. Plan de développement

| Étape | Contenu | État |
|---|---|---|
| 1 | GymCore : domaine, calculs, chrono, formats, bibliothèque, RIR + 59 tests | fait, compilé et testé |
| 2 | Modèles SwiftData, services, ViewModels + 39 tests | fait, testé contre une émulation de SwiftData |
| 3 | Design system, écrans séance, exercices, historique, statistiques | fait, typé contre un stub SwiftUI |
| 4 | UX de séance, phase 1 (`UX_SEANCE.md`) : RIR, enchaînement des séries, ligne fantôme, « précédent », annulation, repos manuel, mini-chrono, écran allumé, répéter une séance | fait, typé et testé hors Xcode |
| 5 | Premier build Xcode, essais complets sur simulateur (iOS 26) | fait, validé le 26/09/2026 |
| 5 bis | **Essais en séance réelle sur iPhone** (vibrations, écran allumé, notifications, usage à une main) | à faire |
| 6 | UX phase 2 : balayage entre exercices, sélection multiple, roue de saisie, message avant autorisation des notifications, statistiques RIR | à faire |
| 7 | Live Activity du repos (étape séparée, non bloquante) | à faire |
| 8 | Avant publication : schéma SwiftData versionné (`VersionedSchema`), icône définitive, capacité « Time Sensitive Notifications » (compte développeur payant) | à faire |
