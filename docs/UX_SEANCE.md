# Expérience de séance — spécification

Objectif : vitesse maximale, minimum de taps, pas de clavier, utilisation à une main, aucune friction
pendant l'effort. Ce document fait référence pour le parcours de séance. Toute évolution du parcours
doit d'abord le mettre à jour.

Légende de l'état : **P1** = implémenté en phase 1 · **P2** = phase suivante · **LA** = étape Live Activity.

---

## 1. Boucle d'une série

| # | Étape | Comportement | État |
|---|---|---|---|
| 1 | Série préparée | Les valeurs de la prochaine série sont déjà dans les contrôles : charge, répétitions, durée selon le suivi, RIR. | P1 |
| 2 | Ajustement | Boutons − / + (appui long accéléré) et pastilles RIR. | P1 |
| 3 | Validation | Un tap sur **« Valider série N »**, bouton pleine largeur tout en bas de l'écran. Le bouton affiche les valeurs : « 80 kg × 8 · RIR 2 ». | P1 |
| 4 | Enregistrement | La série est sauvegardée immédiatement (SwiftData). | P1 |
| 5 | Série suivante | Préparée automatiquement avec les mêmes valeurs (charge, reps, durée, RIR). Aucune création manuelle de série. | P1 |
| 6 | Répétition | Nombre illimité de séries. | P1 |

- Le bouton « + Série » (séries planifiées) est retiré. **P1**
- **Ligne fantôme** : sous les séries validées, une ligne en surbrillance « Série N · en préparation »
  reflète en direct les valeurs des contrôles. Les séries validées ont une coche verte. **P1**
- **Colonne « précédent »** : chaque ligne affiche la série de même rang lors de la dernière séance
  sur l'exercice (« préc. 80 × 8 @2 »), ghost compris. **P1**
- **Annulation** : pendant 4 secondes après une validation, un bandeau « Série N enregistrée · Annuler »
  permet de la retirer. Les contrôles reprennent alors ses valeurs. **P1**
- **Double validation** : une seconde validation moins de 0,6 s après la précédente est ignorée. **P1**
- Une série sans répétition (ou sans durée pour un exercice chronométré) ne peut pas être validée. **P1**
- Toucher une série validée ouvre sa modification (mêmes contrôles, RIR compris). Balayage = suppression. **P1**

## 2. RIR (répétitions en réserve)

```
RIR   [0] [1] [2] [3] [4] [5+]
```

| Règle | Détail | État |
|---|---|---|
| Valeurs | 0, 1, 2, 3, 4, 5 (affiché « 5+ » : 5 ou plus). | P1 |
| Facultatif | `nil` = non renseigné. | P1 |
| Désélection | Toucher la pastille déjà sélectionnée revient à « non renseigné ». Le libellé « RIR — » indique l'absence de valeur. | P1 |
| Préremplissage | RIR de la série précédente de la séance, sinon celui de la série de même rang lors de la dernière séance, sinon non renseigné. | P1 |
| Enregistrement | Par série : `ExerciseSet.rir: Int?`, `SetSnapshot.rir: Int?`. | P1 |
| Visibilité | Uniquement si l'exercice enregistre des répétitions et n'est ni du cardio ni de la mobilité. Masqué pour les exercices en durée. | P1 |
| Réglage global | « Suivre le RIR » (activé par défaut). Désactivé : pastilles masquées, RIR non enregistré. | P1 |
| Emplacement | Entre les contrôles −/+ et le bouton Valider. | P1 |
| Affichage | Séries validées « Série 1 · 8 reps · 80 kg · RIR 2 », dernière performance et historique (« 80 × 8 @2 »). | P1 |
| Statistiques | 1RM estimé corrigé par le RIR, séries difficiles (RIR ≤ 3) par muscle et par semaine, suggestion de progression. | P2 |

## 3. Repos

### Durée
- Définie **par exercice**, parmi : 30 s, 1 min, 1 min 30, 2 min, 2 min 30, 3 min, 3 min 30, 4 min. **P1**
- Visible et modifiable dans l'en-tête de l'exercice pendant la séance (« Repos 2 min »), et par appui
  long sur le bandeau du chrono. **P1**
- Le choix est **enregistré sur l'exercice** : il s'applique aux séries suivantes et aux prochaines
  séances. **P1**
- Pour un exercice intégré, ce changement le marque « Modifié » (valeurs d'origine restaurables). **P1**

### Démarrage manuel
1. L'utilisateur valide la série.
2. La série suivante est préparée.
3. Un gros bouton **« Démarrer le repos · 2 min »** apparaît à la place du bandeau.
4. Le chrono ne démarre **que** sur ce tap (ou un tap sur le bandeau au repos). **P1**

La validation et le démarrage du repos sont deux actions distinctes. Valider une nouvelle série arrête
le repos ou le dépassement en cours (la série marque la fin du repos). **P1**

### Bandeau du chrono

| État | Contenu | Actions |
|---|---|---|
| Au repos | « Repos 2 min » | tap = démarrer · appui long = changer la durée |
| Après validation | Bouton « Démarrer le repos · 2 min » | tap = démarrer · appui long = durée · ✕ = masquer |
| En cours | temps restant, anneau de progression | anneau = pause / reprise · ↺ = recommencer depuis la durée initiale · −15 / +15 · ✕ = arrêter · appui long = durée |
| En pause | « EN PAUSE », temps figé | mêmes actions |
| Dépassement | « +0:42 » qui compte vers le haut | ↺ = relancer · ✕ = fermer · disparaît aussi à la validation suivante |

- **±15 s** : ne modifient que le chrono en cours, jamais la durée enregistrée sur l'exercice. **P1**
- **Recommencer** : repart de la durée initiale du repos lancé, sans les ±15 s. **P1**
- Fin du repos au premier plan : vibration forte et passage en dépassement. **P1**
- Changer d'exercice ne touche pas au chrono. **P1**
- Dépassement de plus de 30 min au retour dans l'app : bandeau effacé. **P1**

### Mini-chrono permanent
Pendant une séance, dès qu'un repos est en cours, en pause ou en dépassement, une pastille
« ⏱ 1:24 » (ou « +0:42 ») reste visible. **P1**
- sur l'écran de l'exercice : bandeau complet ;
- dans la liste de sélection des exercices : pastille en bas (zone du pouce) ;
- dans les onglets Historique, Stats, Exercices : pastille en bas ; un tap ramène à la séance.

### Arrière-plan et interruption
- Le chrono est calculé depuis une heure de fin enregistrée : exact après mise en arrière-plan,
  verrouillage, appel ou fermeture de l'app. **P1**
- Une notification locale est programmée à la fin du repos. **P1**
- L'autorisation de notification est demandée au **premier démarrage d'un repos**, pas au lancement. **P1**
- Message explicatif avant la demande système ; si refusée : mention discrète « Alertes de fin de repos
  désactivées » avec lien vers Réglages iOS. **P2**
- L'app reste pleinement fonctionnelle sans notification ni Live Activity. **P1**

## 4. Écran maintenu allumé

- Actif uniquement pendant une séance en cours et app au premier plan. **P1**
- Désactivé automatiquement à la fin ou à l'abandon de la séance et en arrière-plan. **P1**
- Réglage « Garder l'écran allumé pendant la séance » (activé par défaut). **P1**
- Décision centralisée (`ScreenAwakePolicy`) réévaluée à chaque changement de séance, de réglage ou
  de cycle de vie de l'app. **P1**

## 5. Navigation

| Point | Détail | État |
|---|---|---|
| Exercice suivant | Bouton « Exercice suivant : Dips → » sous la ligne fantôme ; « Ajouter un exercice » s'il n'y en a pas. | P1 |
| Puces des exercices | En haut de l'écran, tap = aller à l'exercice. | P1 |
| Balayage horizontal | Exercice précédent / suivant, avec flèches visibles en complément. | P2 |
| Exercice déjà présent | Le choisir dans la liste navigue vers lui au lieu de l'ajouter une seconde fois. | P2 |
| Sélection multiple | Ajouter plusieurs exercices en une fois. | P2 |
| Chrono | Conservé lors des changements d'exercice. | P1 |

## 6. Saisie directe sans clavier

Toucher la charge ou les répétitions ouvre une roue de sélection facultative (valeurs récentes en premier,
grands écarts rapides, fermeture en un geste). Les boutons −/+ restent le contrôle principal. **P2**

## 7. Répéter une séance

- Accessible depuis la dernière séance sur l'accueil et depuis le détail d'une séance de l'historique. **P1**
- Crée une nouvelle séance avec les mêmes exercices dans le même ordre. **P1**
- La séance d'origine n'est jamais modifiée. **P1**
- Aucune série n'est recopiée : les performances passées servent de préremplissage et de colonne
  « précédent ». **P1**
- Exercices supprimés depuis : ignorés. Impossible si une séance est déjà en cours (bouton désactivé). **P1**

## 8. Live Activity (étape séparée, non bloquante)

Comportement attendu, pour l'étape **LA** :
- Démarre quand un repos démarre, se met à jour à la pause, aux ±15 s, au redémarrage ; se termine à
  l'arrêt du repos, à la validation suivante ou à la fin de séance.
- Écran verrouillé : nom de l'exercice, « Série N suivante », compte à rebours (`Text(timerInterval:)`),
  barre de progression, bouton « Passer » (App Intent).
- Dynamic Island compacte : icône + temps restant ; étendue : exercice, temps, ±15 s, Passer.
- Dépassement : affiche « +0:42 » pendant 30 min au maximum.
- Aucune dépendance : si les Live Activities sont désactivées ou indisponibles, le parcours est identique.

## 9. Fin de séance et historique

- « Terminer » (en haut à droite, volontairement hors de portée immédiate) → confirmation. **P1**
- Séries sans valeur et exercices vides écartés ; chrono arrêté ; écran rendu à la veille. **P1**
- Historique : séries avec RIR. **P1**
- « Abandonner » isolé derrière une seconde confirmation ; écran de résumé de séance. **P2**

---

## 10. Phase 1 — implémentation

| Élément | Code | Tests |
|---|---|---|
| RIR : valeurs, libellé « 5+ », désélection, applicabilité | `GymCore/Domain/RIR.swift` | `SessionFlowTests` |
| RIR persisté par série | `ExerciseSet.rir`, `SetSnapshot.rir`, `WorkoutService.completeSet/updateSet` | `testRIRIsStoredPerSetAndNilStaysNil` |
| Pastilles RIR | `DesignSystem/Components/RIRSelector.swift` | `testRIRIsOptionalAndCanBeCleared`, `testRIRHiddenForDurationAndIgnoredWhenDisabled` |
| Enchaînement, préremplissage (charge, reps, RIR) | `ActiveWorkoutViewModel.validateSet/refreshDraft`, `SetPrefill` | `testNextSetReusesWeightRepsAndRIR`, `testPrefillCarriesRIR` |
| Bouton Valider avec valeurs | `WorkoutControlPanel`, `SetFormatter.validationSummary` | `testFormattingWithRIR` |
| Ligne fantôme, colonne « précédent » | `ExerciseLogView` (`GhostSetRow`, `SetRow`), `SetFormatter.compact` | `testLastPerformanceAndPreviousColumn` |
| Annulation 4 s | `ActiveWorkoutViewModel.undoLastValidation`, `UndoToast` | `testUndoRemovesLastSetAndRestoresValues` |
| Double validation (0,6 s) | `ActiveWorkoutViewModel.validateSet` | `testDoubleValidationCreatesOneSet` |
| Repos manuel, pause, recommencer, ±15 s, arrêt, dépassement | `RestTimerController`, `RestTimerBar` | `testRestDoesNotStartOnValidation`, `testRestStartsOnlyOnStartRest`, `testPlusMinus15DoNotChangeStoredDuration`, `testPauseResumeAndOvertime`, `testRestOvertime` |
| Durée de repos par exercice depuis la séance | `ActiveWorkoutViewModel.setRestDuration`, `RestDurationMenuItems` | `testRestDurationIsStoredOnExerciseAndUsedForAllSets` |
| Mini-chrono permanent | `DesignSystem/Components/MiniRestTimer.swift`, `RootView`, `ExercisePickerView` | — (vue) |
| Écran allumé | `ScreenAwakePolicy`, `ScreenAwakeService`, `AppServices.refreshScreenAwake`, `SettingsView` | `testScreenAwakePolicy` |
| Répéter une séance | `WorkoutService.startSession(repeating:)`, `ActiveWorkoutViewModel.repeatSession`, accueil, détail de séance | `testRepeatSessionCopiesExercisesNotSets`, `testRepeatSessionKeepsOriginalAndCopiesNoSets` |
| Autorisation de notification au premier repos | `ActiveWorkoutViewModel.startRest` | — |

Retiré : bouton « + Série » et création de séries planifiées (`addPlannedSet`). Les séries non réalisées
éventuellement présentes dans d'anciennes données restent écartées à la fin de la séance.
