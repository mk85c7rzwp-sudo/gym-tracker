# Bibliothèque d'exercices intégrée

Version 1 · **281 exercices**. Fichier généré par `swift run ExerciseLibraryDoc` (dossier `Packages/GymCore`) : ne pas modifier à la main.

Colonnes : **Suivi** = ce qui est enregistré à chaque série ; **Incr.** = incrément de charge (de lest pour « Poids du corps (+ lest) », sans objet pour les suivis sans charge) ; **U** = unilatéral.

## Synthèse

| Groupe musculaire principal | Exercices |
|---|---|
| Pectoraux | 26 |
| Dos | 28 |
| Épaules | 31 |
| Biceps | 16 |
| Triceps | 18 |
| Avant-bras | 6 |
| Trapèzes | 4 |
| Cou | 4 |
| Abdominaux | 19 |
| Obliques | 9 |
| Lombaires | 7 |
| Quadriceps | 32 |
| Ischio-jambiers | 14 |
| Fessiers | 15 |
| Adducteurs | 7 |
| Abducteurs | 6 |
| Mollets | 8 |
| Corps entier | 18 |
| Cardio | 13 |

| Équipement | Exercices |
|---|---|
| Poids du corps | 58 |
| Barre | 32 |
| Barre EZ | 4 |
| Haltères | 48 |
| Kettlebell | 9 |
| Poulie | 32 |
| Machine guidée | 31 |
| Smith machine | 10 |
| Élastique | 14 |
| TRX / sangles | 9 |
| Banc | 8 |
| Barre de traction | 8 |
| Medicine ball | 5 |
| Appareil cardio | 8 |
| Autre | 5 |

| Suivi | Exercices |
|---|---|
| Charge et reps | 168 |
| Poids du corps (+ lest) | 35 |
| Reps seules | 46 |
| Durée | 29 |
| Charge et durée | 3 |

## Pectoraux (26)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Développé couché (barre) | Triceps, Épaules | Barre | Poussée horizontale | Charge et reps | 3 min | 2,5 kg |  | bench press, DC | `barbell-bench-press` |
| Développé couché (haltères) | Triceps, Épaules | Haltères | Poussée horizontale | Charge et reps | 2 min | 2 kg |  | dumbbell bench press | `dumbbell-bench-press` |
| Développé couché (Smith machine) | Triceps, Épaules | Smith machine | Poussée horizontale | Charge et reps | 2 min 30 | 2,5 kg |  | smith bench press | `smith-bench-press` |
| Presse pectorale (machine) | Triceps, Épaules | Machine guidée | Poussée horizontale | Charge et reps | 2 min | 5 kg |  | chest press | `machine-chest-press` |
| Développé incliné (barre) | Épaules, Triceps | Barre | Poussée horizontale | Charge et reps | 2 min 30 | 2,5 kg |  | incline bench press | `barbell-incline-bench-press` |
| Développé incliné (haltères) | Épaules, Triceps | Haltères | Poussée horizontale | Charge et reps | 2 min | 2 kg |  | incline dumbbell press | `dumbbell-incline-bench-press` |
| Développé incliné (Smith machine) | Épaules, Triceps | Smith machine | Poussée horizontale | Charge et reps | 2 min 30 | 2,5 kg |  | smith incline press | `smith-incline-bench-press` |
| Presse pectorale inclinée (machine) | Épaules, Triceps | Machine guidée | Poussée horizontale | Charge et reps | 2 min | 5 kg |  | incline chest press | `machine-incline-chest-press` |
| Développé décliné (barre) | Triceps | Barre | Poussée horizontale | Charge et reps | 2 min 30 | 2,5 kg |  | decline bench press | `barbell-decline-bench-press` |
| Développé décliné (haltères) | Triceps | Haltères | Poussée horizontale | Charge et reps | 2 min | 2 kg |  | decline dumbbell press | `dumbbell-decline-bench-press` |
| Floor press (haltères) | Triceps | Haltères | Poussée horizontale | Charge et reps | 2 min | 2 kg |  | développé au sol | `dumbbell-floor-press` |
| Écarté couché (haltères) | Épaules | Haltères | Isolation | Charge et reps | 1 min 30 | 2 kg |  | dumbbell fly, flyes | `dumbbell-fly` |
| Écarté incliné (haltères) | Épaules | Haltères | Isolation | Charge et reps | 1 min 30 | 2 kg |  | incline fly | `dumbbell-incline-fly` |
| Écarté à la poulie vis-à-vis | Épaules | Poulie | Isolation | Charge et reps | 1 min 30 | 2,5 kg |  | cable crossover, cable fly | `cable-crossover` |
| Écarté poulie basse vers haute | Épaules | Poulie | Isolation | Charge et reps | 1 min 30 | 2,5 kg |  | low to high cable fly, pectoraux haut | `cable-low-to-high-fly` |
| Écarté poulie haute vers basse | Épaules | Poulie | Isolation | Charge et reps | 1 min 30 | 2,5 kg |  | high to low cable fly, pectoraux bas | `cable-high-to-low-fly` |
| Pec deck (machine) | Épaules | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | butterfly, machine fly | `pec-deck` |
| Pull-over (haltère) | Dos, Triceps | Haltères | Isolation | Charge et reps | 1 min 30 | 2 kg |  | pullover | `dumbbell-pullover` |
| Pompes | Triceps, Épaules, Abdominaux | Poids du corps | Poussée horizontale | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | push-up, push up | `push-up` |
| Pompes inclinées (mains surélevées) | Triceps, Épaules | Banc | Poussée horizontale | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | incline push-up | `incline-push-up` |
| Pompes déclinées (pieds surélevés) | Épaules, Triceps | Banc | Poussée horizontale | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | decline push-up | `decline-push-up` |
| Dips (pectoraux) | Triceps, Épaules | Poids du corps | Poussée verticale | Poids du corps (+ lest) | 2 min | 2,5 kg |  | chest dips, barres parallèles | `chest-dips` |
| Développé pectoral (élastique) | Triceps | Élastique | Poussée horizontale | Reps seules | 1 min 30 | — |  | band chest press | `band-chest-press` |
| Pompes (TRX) | Triceps, Épaules, Abdominaux | TRX / sangles | Poussée horizontale | Reps seules | 1 min 30 | — |  | trx push-up | `suspension-push-up` |
| Passe poitrine (medicine ball) | Triceps, Épaules | Medicine ball | Poussée horizontale | Charge et reps | 2 min | 1 kg |  | chest pass | `medicine-ball-chest-pass` |
| Étirement des pectoraux (encadrement de porte) | Épaules | Poids du corps | Mobilité | Durée | 30 s | — |  | doorway stretch, pec stretch | `doorway-chest-stretch` |

## Dos (28)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Tractions pronation | Biceps, Avant-bras | Barre de traction | Tirage vertical | Poids du corps (+ lest) | 2 min | 2,5 kg |  | pull-up, pull up | `pull-up` |
| Tractions supination | Biceps | Barre de traction | Tirage vertical | Poids du corps (+ lest) | 2 min | 2,5 kg |  | chin-up, chin up | `chin-up` |
| Tractions prise neutre | Biceps, Avant-bras | Barre de traction | Tirage vertical | Poids du corps (+ lest) | 2 min | 2,5 kg |  | neutral grip pull-up, hammer pull-up | `neutral-grip-pull-up` |
| Tractions assistées (élastique) | Biceps | Élastique | Tirage vertical | Reps seules | 1 min 30 | — |  | assisted pull-up | `band-assisted-pull-up` |
| Tirage vertical prise large (poulie) | Biceps | Poulie | Tirage vertical | Charge et reps | 2 min | 2,5 kg |  | lat pulldown, tirage poitrine | `lat-pulldown` |
| Tirage vertical prise serrée neutre (poulie) | Biceps | Poulie | Tirage vertical | Charge et reps | 2 min | 2,5 kg |  | close grip pulldown, v-bar pulldown | `close-grip-lat-pulldown` |
| Tirage vertical supination (poulie) | Biceps | Poulie | Tirage vertical | Charge et reps | 2 min | 2,5 kg |  | reverse grip pulldown, underhand pulldown | `reverse-grip-lat-pulldown` |
| Tirage vertical unilatéral (poulie) | Biceps | Poulie | Tirage vertical | Charge et reps | 2 min | 2,5 kg | oui | single arm pulldown | `single-arm-lat-pulldown` |
| Tirage vertical (machine) | Biceps | Machine guidée | Tirage vertical | Charge et reps | 2 min | 5 kg |  | machine pulldown | `machine-lat-pulldown` |
| Pull-over à la poulie (bras tendus) | Triceps | Poulie | Isolation | Charge et reps | 1 min 30 | 2,5 kg |  | straight arm pulldown, cable pullover | `straight-arm-pulldown` |
| Rowing barre pronation | Biceps, Lombaires, Trapèzes | Barre | Tirage horizontal | Charge et reps | 2 min 30 | 2,5 kg |  | bent over row, barbell row | `barbell-row` |
| Rowing barre supination | Biceps, Lombaires | Barre | Tirage horizontal | Charge et reps | 2 min 30 | 2,5 kg |  | underhand row, yates row | `barbell-row-underhand` |
| Rowing Pendlay (barre) | Biceps, Lombaires, Trapèzes | Barre | Tirage horizontal | Charge et reps | 2 min 30 | 2,5 kg |  | pendlay row | `pendlay-row` |
| Rowing T-bar | Biceps, Trapèzes | Barre | Tirage horizontal | Charge et reps | 2 min 30 | 2,5 kg |  | t-bar row, landmine row | `t-bar-row` |
| Rowing unilatéral (haltère) | Biceps | Haltères | Tirage horizontal | Charge et reps | 2 min | 2 kg | oui | one arm dumbbell row, rowing un bras | `dumbbell-row` |
| Rowing buste appuyé (haltères) | Biceps, Épaules | Haltères | Tirage horizontal | Charge et reps | 2 min | 2 kg |  | chest supported row, seal row | `chest-supported-dumbbell-row` |
| Tirage horizontal (poulie basse) | Biceps, Trapèzes | Poulie | Tirage horizontal | Charge et reps | 2 min | 2,5 kg |  | seated cable row, tirage assis | `seated-cable-row` |
| Tirage horizontal prise large (poulie) | Épaules, Trapèzes | Poulie | Tirage horizontal | Charge et reps | 2 min | 2,5 kg |  | wide grip cable row | `wide-grip-cable-row` |
| Tirage horizontal unilatéral (poulie) | Biceps | Poulie | Tirage horizontal | Charge et reps | 2 min | 2,5 kg | oui | single arm cable row | `single-arm-cable-row` |
| Rowing assis (machine) | Biceps, Trapèzes | Machine guidée | Tirage horizontal | Charge et reps | 2 min | 5 kg |  | machine row, seated row machine | `machine-row` |
| Rowing (Smith machine) | Biceps, Lombaires | Smith machine | Tirage horizontal | Charge et reps | 2 min 30 | 2,5 kg |  | smith row | `smith-row` |
| Rowing unilatéral (kettlebell) | Biceps | Kettlebell | Tirage horizontal | Charge et reps | 2 min | 4 kg | oui | kettlebell row | `kettlebell-row` |
| Tirage horizontal (élastique) | Biceps | Élastique | Tirage horizontal | Reps seules | 1 min 30 | — |  | band row | `band-row` |
| Rowing inversé (poids du corps) | Biceps, Épaules | Poids du corps | Tirage horizontal | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | inverted row, australian pull-up | `inverted-row` |
| Rowing (TRX) | Biceps, Épaules | TRX / sangles | Tirage horizontal | Reps seules | 1 min 30 | — |  | trx row | `suspension-row` |
| Rack pull (barre) | Lombaires, Trapèzes, Fessiers, Avant-bras | Barre | Hip hinge | Charge et reps | 3 min | 2,5 kg |  | rack pull, soulevé partiel | `rack-pull` |
| Rotation thoracique (quadrupédie) | Épaules | Poids du corps | Mobilité | Reps seules | 30 s | — | oui | thoracic rotation, thread the needle | `thoracic-rotation` |
| Posture de l'enfant | Lombaires | Poids du corps | Mobilité | Durée | 30 s | — |  | child's pose, étirement du dos | `childs-pose` |

## Épaules (31)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Développé militaire (barre) | Triceps, Abdominaux | Barre | Poussée verticale | Charge et reps | 2 min 30 | 2,5 kg |  | overhead press, OHP, military press | `overhead-press` |
| Développé militaire assis (barre) | Triceps | Barre | Poussée verticale | Charge et reps | 2 min 30 | 2,5 kg |  | seated overhead press | `seated-barbell-press` |
| Développé épaules assis (haltères) | Triceps | Haltères | Poussée verticale | Charge et reps | 2 min | 2 kg |  | dumbbell shoulder press, seated dumbbell press | `dumbbell-shoulder-press` |
| Développé épaules debout (haltères) | Triceps, Abdominaux | Haltères | Poussée verticale | Charge et reps | 2 min | 2 kg |  | standing dumbbell press | `standing-dumbbell-press` |
| Développé épaule unilatéral (haltère) | Triceps, Obliques | Haltères | Poussée verticale | Charge et reps | 2 min | 2 kg | oui | single arm shoulder press | `single-arm-dumbbell-press` |
| Développé Arnold (haltères) | Triceps | Haltères | Poussée verticale | Charge et reps | 2 min | 2 kg |  | arnold press | `arnold-press` |
| Presse épaules (machine) | Triceps | Machine guidée | Poussée verticale | Charge et reps | 2 min | 5 kg |  | machine shoulder press | `machine-shoulder-press` |
| Développé militaire (Smith machine) | Triceps | Smith machine | Poussée verticale | Charge et reps | 2 min 30 | 2,5 kg |  | smith shoulder press | `smith-shoulder-press` |
| Développé épaule (kettlebell) | Triceps, Obliques | Kettlebell | Poussée verticale | Charge et reps | 2 min | 4 kg | oui | kettlebell press | `kettlebell-press` |
| Développé landmine (barre) | Pectoraux, Triceps | Barre | Poussée verticale | Charge et reps | 2 min 30 | 2,5 kg | oui | landmine press | `landmine-press` |
| Push press (barre) | Triceps, Quadriceps | Barre | Poussée verticale | Charge et reps | 2 min 30 | 2,5 kg |  | push press | `push-press` |
| Pompes pike | Triceps | Poids du corps | Poussée verticale | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | pike push-up | `pike-push-up` |
| Pompes en équilibre | Triceps | Poids du corps | Poussée verticale | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | handstand push-up, HSPU | `handstand-push-up` |
| Élévations latérales (haltères) | Trapèzes | Haltères | Élévation d'épaule | Charge et reps | 1 min 30 | 2 kg |  | lateral raise | `dumbbell-lateral-raise` |
| Élévation latérale unilatérale (poulie) | Trapèzes | Poulie | Élévation d'épaule | Charge et reps | 1 min 30 | 2,5 kg | oui | cable lateral raise | `cable-lateral-raise` |
| Élévations latérales (machine) | — | Machine guidée | Élévation d'épaule | Charge et reps | 1 min 30 | 5 kg |  | machine lateral raise | `machine-lateral-raise` |
| Élévations latérales (élastique) | — | Élastique | Élévation d'épaule | Reps seules | 1 min 30 | — |  | band lateral raise | `band-lateral-raise` |
| Élévations frontales (haltères) | Pectoraux | Haltères | Élévation d'épaule | Charge et reps | 1 min 30 | 2 kg |  | front raise | `dumbbell-front-raise` |
| Élévations frontales (poulie) | Pectoraux | Poulie | Élévation d'épaule | Charge et reps | 1 min 30 | 2,5 kg |  | cable front raise | `cable-front-raise` |
| Oiseau (haltères) | Trapèzes, Dos | Haltères | Isolation | Charge et reps | 1 min 30 | 2 kg |  | rear delt fly, reverse fly, deltoïdes postérieurs | `dumbbell-rear-delt-fly` |
| Oiseau (machine) | Trapèzes, Dos | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | reverse pec deck, rear delt machine | `reverse-pec-deck` |
| Oiseau à la poulie vis-à-vis | Trapèzes | Poulie | Isolation | Charge et reps | 1 min 30 | 2,5 kg |  | cable rear delt fly | `cable-rear-delt-fly` |
| Face pull (poulie) | Trapèzes, Dos | Poulie | Tirage horizontal | Charge et reps | 2 min | 2,5 kg |  | face pull | `face-pull` |
| Écartés arrière (élastique) | Trapèzes, Dos | Élastique | Isolation | Reps seules | 1 min 30 | — |  | band pull apart | `band-pull-apart` |
| Rowing menton (barre) | Trapèzes | Barre | Élévation d'épaule | Charge et reps | 1 min 30 | 2,5 kg |  | upright row | `barbell-upright-row` |
| Rotation externe (poulie) | — | Poulie | Isolation | Charge et reps | 1 min 30 | 2,5 kg | oui | external rotation, coiffe des rotateurs, rotator cuff | `cable-external-rotation` |
| Rotation externe (élastique) | — | Élastique | Isolation | Reps seules | 1 min 30 | — | oui | band external rotation, coiffe des rotateurs | `band-external-rotation` |
| Y raise (TRX) | Trapèzes | TRX / sangles | Élévation d'épaule | Reps seules | 1 min 30 | — |  | trx y fly | `suspension-y-raise` |
| Passage d'épaules (élastique) | Pectoraux | Élastique | Mobilité | Reps seules | 30 s | — |  | shoulder dislocates, band pass through | `band-shoulder-dislocate` |
| Cercles de bras | — | Poids du corps | Mobilité | Reps seules | 30 s | — |  | arm circles, moulinets | `arm-circles` |
| Halo (kettlebell) | Abdominaux | Kettlebell | Mobilité | Charge et reps | 30 s | 4 kg |  | kettlebell halo | `kettlebell-halo` |

## Biceps (16)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Curl (barre) | Avant-bras | Barre | Flexion du coude | Charge et reps | 1 min 30 | 2,5 kg |  | barbell curl | `barbell-curl` |
| Curl (barre EZ) | Avant-bras | Barre EZ | Flexion du coude | Charge et reps | 1 min 30 | 2,5 kg |  | ez bar curl | `ez-bar-curl` |
| Curl alterné (haltères) | Avant-bras | Haltères | Flexion du coude | Charge et reps | 1 min 30 | 2 kg | oui | alternating dumbbell curl | `dumbbell-alternating-curl` |
| Curl simultané (haltères) | Avant-bras | Haltères | Flexion du coude | Charge et reps | 1 min 30 | 2 kg |  | dumbbell curl | `dumbbell-curl` |
| Curl marteau (haltères) | Avant-bras | Haltères | Flexion du coude | Charge et reps | 1 min 30 | 2 kg |  | hammer curl | `hammer-curl` |
| Curl incliné (haltères) | — | Haltères | Flexion du coude | Charge et reps | 1 min 30 | 2 kg |  | incline curl | `incline-dumbbell-curl` |
| Curl concentré (haltère) | — | Haltères | Flexion du coude | Charge et reps | 1 min 30 | 2 kg | oui | concentration curl | `concentration-curl` |
| Curl pupitre (barre EZ) | — | Barre EZ | Flexion du coude | Charge et reps | 1 min 30 | 2,5 kg |  | preacher curl, larry scott | `ez-bar-preacher-curl` |
| Curl pupitre unilatéral (haltère) | — | Haltères | Flexion du coude | Charge et reps | 1 min 30 | 2 kg | oui | single arm preacher curl | `dumbbell-preacher-curl` |
| Curl pupitre (machine) | — | Machine guidée | Flexion du coude | Charge et reps | 1 min 30 | 5 kg |  | machine curl | `machine-preacher-curl` |
| Curl (poulie basse) | Avant-bras | Poulie | Flexion du coude | Charge et reps | 1 min 30 | 2,5 kg |  | cable curl | `cable-curl` |
| Curl marteau à la corde (poulie) | Avant-bras | Poulie | Flexion du coude | Charge et reps | 1 min 30 | 2,5 kg |  | rope hammer curl | `cable-rope-hammer-curl` |
| Curl bayésien (poulie) | — | Poulie | Flexion du coude | Charge et reps | 1 min 30 | 2,5 kg | oui | bayesian curl | `bayesian-curl` |
| Spider curl (haltères) | — | Haltères | Flexion du coude | Charge et reps | 1 min 30 | 2 kg |  | spider curl | `spider-curl` |
| Curl (élastique) | — | Élastique | Flexion du coude | Reps seules | 1 min 30 | — |  | band curl | `band-curl` |
| Curl biceps (TRX) | Dos | TRX / sangles | Flexion du coude | Reps seules | 1 min 30 | — |  | trx curl | `suspension-curl` |

## Triceps (18)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Développé couché prise serrée (barre) | Pectoraux, Épaules | Barre | Poussée horizontale | Charge et reps | 2 min 30 | 2,5 kg |  | close grip bench press, CGBP | `close-grip-bench-press` |
| Dips (triceps) | Pectoraux, Épaules | Poids du corps | Poussée verticale | Poids du corps (+ lest) | 2 min | 2,5 kg |  | triceps dips, barres parallèles | `triceps-dips` |
| Dips entre deux bancs | Pectoraux, Épaules | Banc | Extension du coude | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | bench dips | `bench-dips` |
| Dips assis (machine) | Pectoraux | Machine guidée | Extension du coude | Charge et reps | 1 min 30 | 5 kg |  | seated dip machine | `machine-dips` |
| Barre au front (barre EZ) | — | Barre EZ | Extension du coude | Charge et reps | 1 min 30 | 2,5 kg |  | skull crusher, lying triceps extension | `ez-bar-skull-crusher` |
| Extension triceps allongé (haltères) | — | Haltères | Extension du coude | Charge et reps | 1 min 30 | 2 kg |  | dumbbell skull crusher | `dumbbell-skull-crusher` |
| Extension triceps nuque (haltère) | — | Haltères | Extension du coude | Charge et reps | 1 min 30 | 2 kg |  | overhead triceps extension, french press | `dumbbell-overhead-extension` |
| Extension triceps nuque unilatérale (haltère) | — | Haltères | Extension du coude | Charge et reps | 1 min 30 | 2 kg | oui | single arm overhead extension | `single-arm-overhead-extension` |
| Extension triceps à la corde (poulie haute) | — | Poulie | Extension du coude | Charge et reps | 1 min 30 | 2,5 kg |  | rope pushdown, triceps pushdown | `rope-pushdown` |
| Extension triceps barre (poulie haute) | — | Poulie | Extension du coude | Charge et reps | 1 min 30 | 2,5 kg |  | bar pushdown | `bar-pushdown` |
| Extension triceps supination (poulie haute) | — | Poulie | Extension du coude | Charge et reps | 1 min 30 | 2,5 kg |  | reverse grip pushdown | `reverse-grip-pushdown` |
| Extension triceps unilatérale (poulie) | — | Poulie | Extension du coude | Charge et reps | 1 min 30 | 2,5 kg | oui | single arm pushdown | `single-arm-pushdown` |
| Extension triceps nuque (poulie) | — | Poulie | Extension du coude | Charge et reps | 1 min 30 | 2,5 kg |  | cable overhead extension | `cable-overhead-extension` |
| Kickback (haltère) | — | Haltères | Extension du coude | Charge et reps | 1 min 30 | 2 kg | oui | triceps kickback | `dumbbell-kickback` |
| Extension triceps (machine) | — | Machine guidée | Extension du coude | Charge et reps | 1 min 30 | 5 kg |  | triceps machine | `machine-triceps-extension` |
| Pompes diamant | Pectoraux, Épaules | Poids du corps | Poussée horizontale | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | diamond push-up, pompes serrées | `diamond-push-up` |
| Extension triceps (élastique) | — | Élastique | Extension du coude | Reps seules | 1 min 30 | — |  | band pushdown | `band-pushdown` |
| Extension triceps (TRX) | Abdominaux | TRX / sangles | Extension du coude | Reps seules | 1 min 30 | — |  | trx triceps extension | `suspension-triceps-extension` |

## Avant-bras (6)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Curl poignets (barre) | — | Barre | Isolation | Charge et reps | 1 min 30 | 2,5 kg |  | wrist curl | `barbell-wrist-curl` |
| Curl poignets (haltères) | — | Haltères | Isolation | Charge et reps | 1 min 30 | 2 kg |  | dumbbell wrist curl | `dumbbell-wrist-curl` |
| Extension des poignets (haltères) | — | Haltères | Isolation | Charge et reps | 1 min 30 | 2 kg |  | reverse wrist curl | `dumbbell-wrist-extension` |
| Curl inversé (barre EZ) | Biceps | Barre EZ | Flexion du coude | Charge et reps | 1 min 30 | 2,5 kg |  | reverse curl, curl pronation | `ez-bar-reverse-curl` |
| Marche du fermier (haltères) | Trapèzes, Abdominaux | Haltères | Locomotion | Charge et durée | 1 min 30 | 2 kg |  | farmer walk, farmer carry | `dumbbell-farmer-walk` |
| Suspension à la barre | Dos, Épaules | Barre de traction | Isolation | Durée | 1 min | — |  | dead hang, suspension passive | `dead-hang` |

## Trapèzes (4)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Shrugs (barre) | Avant-bras | Barre | Élévation d'épaule | Charge et reps | 1 min 30 | 2,5 kg |  | shrug, haussements d'épaules | `barbell-shrug` |
| Shrugs (haltères) | Avant-bras | Haltères | Élévation d'épaule | Charge et reps | 1 min 30 | 2 kg |  | dumbbell shrug | `dumbbell-shrug` |
| Shrugs (Smith machine) | — | Smith machine | Élévation d'épaule | Charge et reps | 1 min 30 | 2,5 kg |  | smith shrug | `smith-shrug` |
| Shrugs (poulie) | — | Poulie | Élévation d'épaule | Charge et reps | 1 min 30 | 2,5 kg |  | cable shrug | `cable-shrug` |

## Cou (4)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Flexion du cou (élastique) | — | Élastique | Isolation | Reps seules | 1 min 30 | — |  | neck flexion | `neck-flexion-band` |
| Extension du cou (élastique) | Trapèzes | Élastique | Isolation | Reps seules | 1 min 30 | — |  | neck extension | `neck-extension-band` |
| Flexion latérale du cou (élastique) | — | Élastique | Isolation | Reps seules | 1 min 30 | — | oui | neck side bend | `neck-lateral-flexion-band` |
| Extension du cou (machine) | Trapèzes | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | neck machine | `machine-neck-extension` |

## Abdominaux (19)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Crunch | — | Poids du corps | Gainage | Poids du corps (+ lest) | 1 min | 2,5 kg |  | crunch | `crunch` |
| Crunch à la poulie haute (à genoux) | — | Poulie | Gainage | Charge et reps | 1 min | 2,5 kg |  | cable crunch | `cable-crunch` |
| Crunch (machine) | — | Machine guidée | Gainage | Charge et reps | 1 min | 5 kg |  | ab machine | `machine-crunch` |
| Crunch décliné (banc) | — | Banc | Gainage | Poids du corps (+ lest) | 1 min | 2,5 kg |  | decline crunch | `decline-crunch` |
| Sit-up | — | Poids du corps | Gainage | Poids du corps (+ lest) | 1 min | 2,5 kg |  | sit up, relevé de buste | `sit-up` |
| Crunch inversé | — | Poids du corps | Gainage | Reps seules | 1 min | — |  | reverse crunch | `reverse-crunch` |
| V-ups | — | Poids du corps | Gainage | Reps seules | 1 min | — |  | v-up, jackknife | `v-up` |
| Relevé de jambes suspendu | Avant-bras | Barre de traction | Gainage | Poids du corps (+ lest) | 1 min | 2,5 kg |  | hanging leg raise | `hanging-leg-raise` |
| Relevé de genoux suspendu | Avant-bras | Barre de traction | Gainage | Poids du corps (+ lest) | 1 min | 2,5 kg |  | hanging knee raise | `hanging-knee-raise` |
| Toes to bar | Avant-bras, Dos | Barre de traction | Gainage | Reps seules | 1 min | — |  | toes to bar, T2B | `toes-to-bar` |
| Relevé de jambes (chaise romaine) | — | Machine guidée | Gainage | Poids du corps (+ lest) | 1 min | 2,5 kg |  | captain's chair, vertical knee raise | `captains-chair-leg-raise` |
| Relevé de jambes allongé | — | Poids du corps | Gainage | Reps seules | 1 min | — |  | lying leg raise | `lying-leg-raise` |
| Gainage planche | Épaules, Lombaires | Poids du corps | Gainage | Durée | 1 min | — |  | plank, gainage ventral | `plank` |
| Hollow hold | — | Poids du corps | Gainage | Durée | 1 min | — |  | hollow body hold | `hollow-hold` |
| L-sit | Triceps, Quadriceps | Poids du corps | Gainage | Durée | 1 min | — |  | l sit | `l-sit` |
| Dead bug | — | Poids du corps | Gainage | Reps seules | 1 min | — |  | dead bug | `dead-bug` |
| Roue abdominale | Épaules, Lombaires | Autre | Gainage | Reps seules | 1 min | — |  | ab wheel, ab roller, rollout | `ab-wheel-rollout` |
| Pike (TRX) | Épaules | TRX / sangles | Gainage | Reps seules | 1 min | — |  | trx pike | `suspension-pike` |
| Tirage de genoux (TRX) | — | TRX / sangles | Gainage | Reps seules | 1 min | — |  | trx knee tuck | `suspension-knee-tuck` |

## Obliques (9)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Gainage latéral | Abdominaux, Abducteurs | Poids du corps | Gainage | Durée | 1 min | — | oui | side plank | `side-plank` |
| Crunch vélo | Abdominaux | Poids du corps | Gainage | Reps seules | 1 min | — |  | bicycle crunch | `bicycle-crunch` |
| Russian twist | Abdominaux | Poids du corps | Gainage | Poids du corps (+ lest) | 1 min | 2,5 kg |  | russian twist | `russian-twist` |
| Russian twist (medicine ball) | Abdominaux | Medicine ball | Gainage | Charge et reps | 1 min | 1 kg |  | medicine ball twist | `medicine-ball-russian-twist` |
| Bûcheron (poulie) | Abdominaux, Épaules | Poulie | Gainage | Charge et reps | 1 min | 2,5 kg | oui | woodchop, wood chopper | `cable-woodchop` |
| Pallof press (poulie) | Abdominaux | Poulie | Gainage | Charge et reps | 1 min | 2,5 kg | oui | pallof press, anti-rotation | `pallof-press` |
| Flexion latérale (haltère) | — | Haltères | Gainage | Charge et reps | 1 min | 2 kg | oui | side bend | `dumbbell-side-bend` |
| Lancer rotatif (medicine ball) | Abdominaux, Épaules | Medicine ball | Gainage | Charge et reps | 1 min | 1 kg | oui | rotational throw, side toss | `medicine-ball-rotational-throw` |
| Suitcase carry (haltère) | Avant-bras, Trapèzes | Haltères | Locomotion | Charge et durée | 1 min 30 | 2 kg | oui | suitcase carry | `dumbbell-suitcase-carry` |

## Lombaires (7)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Soulevé de terre (barre) | Fessiers, Ischio-jambiers, Dos, Trapèzes, Avant-bras | Barre | Hip hinge | Charge et reps | 3 min | 2,5 kg |  | deadlift, SDT | `barbell-deadlift` |
| Extension lombaire (banc à 45°) | Fessiers, Ischio-jambiers | Banc | Hip hinge | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | back extension, hyperextension | `back-extension` |
| Extension lombaire (machine) | Fessiers | Machine guidée | Hip hinge | Charge et reps | 2 min | 5 kg |  | back extension machine | `machine-back-extension` |
| Reverse hyper (machine) | Fessiers, Ischio-jambiers | Machine guidée | Hip hinge | Charge et reps | 2 min | 5 kg |  | reverse hyper | `reverse-hyperextension` |
| Superman | Fessiers | Poids du corps | Gainage | Reps seules | 1 min | — |  | superman | `superman` |
| Bird dog | Abdominaux, Fessiers | Poids du corps | Gainage | Reps seules | 1 min | — | oui | bird dog | `bird-dog` |
| Chat-vache | Dos | Poids du corps | Mobilité | Reps seules | 30 s | — |  | cat cow | `cat-cow` |

## Quadriceps (32)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Squat (barre) | Fessiers, Ischio-jambiers, Lombaires | Barre | Squat | Charge et reps | 3 min | 2,5 kg |  | back squat, squat arrière | `barbell-back-squat` |
| Front squat (barre) | Fessiers, Abdominaux | Barre | Squat | Charge et reps | 3 min | 2,5 kg |  | front squat, squat avant | `barbell-front-squat` |
| Squat (Smith machine) | Fessiers | Smith machine | Squat | Charge et reps | 2 min 30 | 2,5 kg |  | smith squat | `smith-squat` |
| Goblet squat (haltère) | Fessiers, Abdominaux | Haltères | Squat | Charge et reps | 2 min | 2 kg |  | goblet squat | `dumbbell-goblet-squat` |
| Goblet squat (kettlebell) | Fessiers, Abdominaux | Kettlebell | Squat | Charge et reps | 2 min | 4 kg |  | kettlebell goblet squat | `kettlebell-goblet-squat` |
| Squat (haltères) | Fessiers | Haltères | Squat | Charge et reps | 2 min | 2 kg |  | dumbbell squat | `dumbbell-squat` |
| Hack squat (machine) | Fessiers | Machine guidée | Squat | Charge et reps | 2 min | 5 kg |  | hack squat | `hack-squat` |
| Belt squat (machine) | Fessiers | Machine guidée | Squat | Charge et reps | 2 min | 5 kg |  | belt squat | `belt-squat` |
| Presse à cuisses (machine) | Fessiers, Ischio-jambiers | Machine guidée | Squat | Charge et reps | 2 min | 5 kg |  | leg press, presse | `leg-press` |
| Presse à cuisses unilatérale (machine) | Fessiers | Machine guidée | Squat | Charge et reps | 2 min | 5 kg | oui | single leg press | `single-leg-press` |
| Leg extension (machine) | — | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | leg extension, extension des jambes | `leg-extension` |
| Squat au poids du corps | Fessiers | Poids du corps | Squat | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | air squat, bodyweight squat | `bodyweight-squat` |
| Squat sauté | Fessiers, Mollets | Poids du corps | Squat | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | jump squat | `jump-squat` |
| Sauts sur box | Fessiers, Mollets | Poids du corps | Squat | Reps seules | 1 min 30 | — |  | box jump, pliométrie | `box-jump` |
| Pistol squat | Fessiers | Poids du corps | Squat | Poids du corps (+ lest) | 1 min 30 | 2,5 kg | oui | pistol squat, squat une jambe | `pistol-squat` |
| Sissy squat | — | Poids du corps | Isolation | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | sissy squat | `sissy-squat` |
| Chaise contre le mur | Fessiers | Poids du corps | Isolation | Durée | 1 min | — |  | wall sit, la chaise | `wall-sit` |
| Squat (TRX) | Fessiers | TRX / sangles | Squat | Reps seules | 1 min 30 | — |  | trx squat | `suspension-squat` |
| Squat bulgare (haltères) | Fessiers, Adducteurs | Haltères | Fente | Charge et reps | 1 min 30 | 2 kg | oui | bulgarian split squat, fente bulgare | `dumbbell-bulgarian-split-squat` |
| Squat bulgare (Smith machine) | Fessiers | Smith machine | Fente | Charge et reps | 1 min 30 | 2,5 kg | oui | smith bulgarian split squat | `smith-bulgarian-split-squat` |
| Squat bulgare (poids du corps) | Fessiers | Poids du corps | Fente | Poids du corps (+ lest) | 1 min 30 | 2,5 kg | oui | bodyweight bulgarian split squat | `bodyweight-bulgarian-split-squat` |
| Fentes avant (haltères) | Fessiers, Adducteurs | Haltères | Fente | Charge et reps | 1 min 30 | 2 kg | oui | dumbbell lunge, forward lunge | `dumbbell-forward-lunge` |
| Fentes arrière (haltères) | Fessiers | Haltères | Fente | Charge et reps | 1 min 30 | 2 kg | oui | reverse lunge | `dumbbell-reverse-lunge` |
| Fentes marchées (haltères) | Fessiers | Haltères | Fente | Charge et reps | 1 min 30 | 2 kg | oui | walking lunge | `dumbbell-walking-lunge` |
| Fentes (barre) | Fessiers | Barre | Fente | Charge et reps | 1 min 30 | 2,5 kg | oui | barbell lunge | `barbell-lunge` |
| Fentes (Smith machine) | Fessiers | Smith machine | Fente | Charge et reps | 1 min 30 | 2,5 kg | oui | smith lunge, smith split squat | `smith-lunge` |
| Fentes au poids du corps | Fessiers | Poids du corps | Fente | Poids du corps (+ lest) | 1 min 30 | 2,5 kg | oui | bodyweight lunge | `bodyweight-lunge` |
| Step-up (haltères) | Fessiers | Haltères | Fente | Charge et reps | 1 min 30 | 2 kg | oui | step up, montée sur banc | `dumbbell-step-up` |
| Step-up (banc) | Fessiers | Banc | Fente | Poids du corps (+ lest) | 1 min 30 | 2,5 kg | oui | bodyweight step up | `bodyweight-step-up` |
| Étirement des fléchisseurs de hanche | — | Poids du corps | Mobilité | Durée | 30 s | — | oui | hip flexor stretch, couch stretch, psoas | `hip-flexor-stretch` |
| Squat profond tenu | Adducteurs, Mollets | Poids du corps | Mobilité | Durée | 30 s | — |  | deep squat hold, goblet squat hold | `deep-squat-hold` |
| Étirement des quadriceps debout | — | Poids du corps | Mobilité | Durée | 30 s | — | oui | quad stretch | `quad-stretch` |

## Ischio-jambiers (14)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Soulevé de terre roumain (barre) | Fessiers, Lombaires | Barre | Hip hinge | Charge et reps | 2 min 30 | 2,5 kg |  | romanian deadlift, RDL | `barbell-romanian-deadlift` |
| Soulevé de terre roumain (haltères) | Fessiers, Lombaires | Haltères | Hip hinge | Charge et reps | 2 min | 2 kg |  | dumbbell RDL | `dumbbell-romanian-deadlift` |
| Soulevé de terre roumain unilatéral (haltère) | Fessiers | Haltères | Hip hinge | Charge et reps | 2 min | 2 kg | oui | single leg RDL | `single-leg-romanian-deadlift` |
| Soulevé de terre roumain (kettlebell) | Fessiers, Lombaires | Kettlebell | Hip hinge | Charge et reps | 2 min | 4 kg |  | kettlebell RDL | `kettlebell-romanian-deadlift` |
| Soulevé de terre jambes tendues (barre) | Fessiers, Lombaires | Barre | Hip hinge | Charge et reps | 2 min 30 | 2,5 kg |  | stiff leg deadlift, SLDL | `stiff-leg-deadlift` |
| Good morning (barre) | Lombaires, Fessiers | Barre | Hip hinge | Charge et reps | 2 min 30 | 2,5 kg |  | good morning | `barbell-good-morning` |
| Leg curl allongé (machine) | Mollets | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | lying leg curl, leg curl | `lying-leg-curl` |
| Leg curl assis (machine) | — | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | seated leg curl | `seated-leg-curl` |
| Leg curl debout unilatéral (machine) | — | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg | oui | standing leg curl | `standing-leg-curl` |
| Nordic curl | — | Poids du corps | Isolation | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | nordic hamstring curl | `nordic-curl` |
| Glute ham raise | Fessiers, Lombaires | Banc | Isolation | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | GHR | `glute-ham-raise` |
| Leg curl (TRX) | Fessiers | TRX / sangles | Isolation | Reps seules | 1 min 30 | — |  | trx hamstring curl | `suspension-leg-curl` |
| Balancements de jambes | Adducteurs, Fessiers | Poids du corps | Mobilité | Reps seules | 30 s | — | oui | leg swings | `leg-swings` |
| Étirement des ischio-jambiers | — | Poids du corps | Mobilité | Durée | 30 s | — |  | hamstring stretch | `hamstring-stretch` |

## Fessiers (15)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Hip thrust (barre) | Ischio-jambiers | Barre | Hip hinge | Charge et reps | 2 min 30 | 2,5 kg |  | hip thrust | `barbell-hip-thrust` |
| Hip thrust (Smith machine) | Ischio-jambiers | Smith machine | Hip hinge | Charge et reps | 2 min 30 | 2,5 kg |  | smith hip thrust | `smith-hip-thrust` |
| Hip thrust (machine) | Ischio-jambiers | Machine guidée | Hip hinge | Charge et reps | 2 min | 5 kg |  | hip thrust machine | `machine-hip-thrust` |
| Hip thrust (haltère) | Ischio-jambiers | Haltères | Hip hinge | Charge et reps | 2 min | 2 kg |  | dumbbell hip thrust | `dumbbell-hip-thrust` |
| Hip thrust unilatéral | Ischio-jambiers | Poids du corps | Hip hinge | Poids du corps (+ lest) | 1 min 30 | 2,5 kg | oui | single leg hip thrust | `single-leg-hip-thrust` |
| Pont fessier | Ischio-jambiers | Poids du corps | Hip hinge | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | glute bridge | `glute-bridge` |
| Pont fessier (barre) | Ischio-jambiers | Barre | Hip hinge | Charge et reps | 2 min 30 | 2,5 kg |  | barbell glute bridge | `barbell-glute-bridge` |
| Soulevé de terre sumo (barre) | Adducteurs, Quadriceps, Ischio-jambiers, Lombaires | Barre | Hip hinge | Charge et reps | 3 min | 2,5 kg |  | sumo deadlift | `barbell-sumo-deadlift` |
| Soulevé de terre (trap bar) | Quadriceps, Ischio-jambiers, Lombaires, Trapèzes | Barre | Hip hinge | Charge et reps | 3 min | 2,5 kg |  | trap bar deadlift, hex bar | `trap-bar-deadlift` |
| Swing (kettlebell) | Ischio-jambiers, Lombaires, Épaules | Kettlebell | Hip hinge | Charge et reps | 1 min 30 | 4 kg |  | kettlebell swing, kb swing | `kettlebell-swing` |
| Pull-through (poulie) | Ischio-jambiers | Poulie | Hip hinge | Charge et reps | 2 min | 2,5 kg |  | cable pull through | `cable-pull-through` |
| Kickback fessier (poulie) | Ischio-jambiers | Poulie | Isolation | Charge et reps | 1 min 30 | 2,5 kg | oui | cable kickback, glute kickback | `cable-glute-kickback` |
| Kickback fessier (machine) | Ischio-jambiers | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg | oui | glute kickback machine | `machine-glute-kickback` |
| Donkey kick | — | Poids du corps | Isolation | Reps seules | 1 min 30 | — | oui | donkey kick, extension de hanche à quatre pattes | `donkey-kick` |
| Mobilité de hanche 90/90 | Adducteurs | Poids du corps | Mobilité | Reps seules | 30 s | — |  | 90/90, hip 90 90 | `hip-90-90` |

## Adducteurs (7)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Adducteurs (machine) | — | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | hip adduction, adductor machine | `hip-adduction-machine` |
| Adduction de hanche (poulie) | — | Poulie | Isolation | Charge et reps | 1 min 30 | 2,5 kg | oui | cable adduction | `cable-hip-adduction` |
| Gainage Copenhague | Obliques | Banc | Gainage | Durée | 1 min | — | oui | copenhagen plank | `copenhagen-plank` |
| Squat sumo (haltère) | Fessiers, Quadriceps | Haltères | Squat | Charge et reps | 2 min | 2 kg |  | sumo squat, plié squat | `dumbbell-sumo-squat` |
| Fentes latérales | Quadriceps, Fessiers | Poids du corps | Fente | Poids du corps (+ lest) | 1 min 30 | 2,5 kg | oui | side lunge, lateral lunge | `side-lunge` |
| Fentes latérales (haltère) | Quadriceps, Fessiers | Haltères | Fente | Charge et reps | 1 min 30 | 2 kg | oui | dumbbell lateral lunge | `dumbbell-side-lunge` |
| Squat cosaque | Quadriceps, Fessiers | Poids du corps | Mobilité | Reps seules | 30 s | — | oui | cossack squat | `cossack-squat` |

## Abducteurs (6)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Abducteurs (machine) | Fessiers | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | hip abduction, abductor machine | `hip-abduction-machine` |
| Abduction de hanche (poulie) | Fessiers | Poulie | Isolation | Charge et reps | 1 min 30 | 2,5 kg | oui | cable abduction | `cable-hip-abduction` |
| Marche latérale (élastique) | Fessiers | Élastique | Locomotion | Reps seules | 1 min 30 | — |  | lateral band walk, monster walk | `band-lateral-walk` |
| Clamshell (élastique) | Fessiers | Élastique | Isolation | Reps seules | 1 min 30 | — | oui | clamshell | `band-clamshell` |
| Abduction de hanche (allongé sur le côté) | Fessiers | Poids du corps | Isolation | Reps seules | 1 min 30 | — | oui | side lying leg raise | `side-lying-leg-raise` |
| Fire hydrant | Fessiers | Poids du corps | Isolation | Reps seules | 1 min 30 | — | oui | fire hydrant | `fire-hydrant` |

## Mollets (8)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Mollets debout (machine) | — | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | standing calf raise, extension des mollets | `standing-calf-raise-machine` |
| Mollets assis (machine) | — | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | seated calf raise | `seated-calf-raise` |
| Mollets à la presse (machine) | — | Machine guidée | Isolation | Charge et reps | 1 min 30 | 5 kg |  | leg press calf raise | `leg-press-calf-raise` |
| Mollets debout (Smith machine) | — | Smith machine | Isolation | Charge et reps | 1 min 30 | 2,5 kg |  | smith calf raise | `smith-calf-raise` |
| Mollets debout unilatéral (haltère) | — | Haltères | Isolation | Charge et reps | 1 min 30 | 2 kg | oui | single leg calf raise | `single-leg-calf-raise` |
| Mollets au poids du corps | — | Poids du corps | Isolation | Poids du corps (+ lest) | 1 min 30 | 2,5 kg |  | bodyweight calf raise | `bodyweight-calf-raise` |
| Mobilité de cheville (genou au mur) | — | Poids du corps | Mobilité | Reps seules | 30 s | — | oui | ankle mobility, knee to wall | `ankle-mobility` |
| Étirement des mollets | — | Poids du corps | Mobilité | Durée | 30 s | — | oui | calf stretch | `calf-stretch` |

## Corps entier (18)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Power clean (barre) | Fessiers, Quadriceps, Trapèzes, Épaules | Barre | Hip hinge | Charge et reps | 3 min | 2,5 kg |  | power clean, épaulé | `barbell-power-clean` |
| Épaulé-jeté (barre) | Quadriceps, Fessiers, Épaules, Triceps | Barre | Hip hinge | Charge et reps | 3 min | 2,5 kg |  | clean and jerk | `barbell-clean-and-jerk` |
| Arraché (barre) | Quadriceps, Fessiers, Épaules, Trapèzes | Barre | Hip hinge | Charge et reps | 3 min | 2,5 kg |  | snatch | `barbell-snatch` |
| Thruster (barre) | Quadriceps, Épaules, Triceps | Barre | Squat | Charge et reps | 2 min 30 | 2,5 kg |  | thruster | `barbell-thruster` |
| Thruster (haltères) | Quadriceps, Épaules | Haltères | Squat | Charge et reps | 2 min | 2 kg |  | dumbbell thruster | `dumbbell-thruster` |
| Arraché unilatéral (haltère) | Fessiers, Épaules | Haltères | Hip hinge | Charge et reps | 2 min | 2 kg | oui | dumbbell snatch | `dumbbell-snatch` |
| Épaulé (kettlebell) | Fessiers, Épaules | Kettlebell | Hip hinge | Charge et reps | 2 min | 4 kg | oui | kettlebell clean | `kettlebell-clean` |
| Arraché (kettlebell) | Fessiers, Épaules | Kettlebell | Hip hinge | Charge et reps | 2 min | 4 kg | oui | kettlebell snatch | `kettlebell-snatch` |
| Turkish get-up (kettlebell) | Épaules, Abdominaux, Fessiers | Kettlebell | Gainage | Charge et reps | 1 min 30 | 4 kg | oui | turkish get up, TGU | `turkish-get-up` |
| Burpees | Pectoraux, Quadriceps | Poids du corps | Cardio | Reps seules | 1 min | — |  | burpee | `burpee` |
| Muscle-up | Dos, Triceps, Pectoraux | Barre de traction | Tirage vertical | Poids du corps (+ lest) | 2 min | 2,5 kg |  | muscle up | `muscle-up` |
| Slam ball (medicine ball) | Abdominaux, Épaules, Dos | Medicine ball | Hip hinge | Charge et reps | 1 min | 1 kg |  | ball slam, medicine ball slam | `medicine-ball-slam` |
| Wall ball (medicine ball) | Quadriceps, Épaules | Medicine ball | Squat | Charge et reps | 1 min | 1 kg |  | wall ball | `wall-ball` |
| Poussée de traîneau | Quadriceps, Fessiers, Mollets | Autre | Locomotion | Charge et durée | 1 min 30 | 5 kg |  | sled push, prowler | `sled-push` |
| Marche de l'ours | Épaules, Abdominaux | Poids du corps | Locomotion | Durée | 1 min | — |  | bear crawl | `bear-crawl` |
| World's greatest stretch | Fessiers, Ischio-jambiers, Dos | Poids du corps | Mobilité | Reps seules | 30 s | — | oui | worlds greatest stretch, fente avec rotation | `worlds-greatest-stretch` |
| Chenille (inchworm) | Ischio-jambiers, Épaules | Poids du corps | Mobilité | Reps seules | 30 s | — |  | inchworm, walkout | `inchworm` |
| Automassage au rouleau | — | Autre | Mobilité | Durée | 30 s | — |  | foam roller, foam rolling | `foam-rolling` |

## Cardio (13)

| Exercice | Muscles secondaires | Équipement | Catégorie | Suivi | Repos | Incr. | U | Alias | Identifiant |
|---|---|---|---|---|---|---|---|---|---|
| Course (tapis) | Quadriceps, Mollets | Appareil cardio | Cardio | Durée | 1 min | — |  | treadmill, running, tapis de course | `treadmill-run` |
| Marche inclinée (tapis) | Fessiers, Mollets | Appareil cardio | Cardio | Durée | 1 min | — |  | incline walk, marche en pente | `treadmill-incline-walk` |
| Vélo d'appartement | Quadriceps | Appareil cardio | Cardio | Durée | 1 min | — |  | bike, vélo stationnaire, spinning | `stationary-bike` |
| Vélo elliptique | Quadriceps, Fessiers | Appareil cardio | Cardio | Durée | 1 min | — |  | elliptical, cross trainer | `elliptical` |
| Rameur | Dos, Quadriceps | Appareil cardio | Cardio | Durée | 1 min | — |  | rower, rowing machine, concept2 | `rowing-machine` |
| Simulateur d'escalier | Fessiers, Quadriceps | Appareil cardio | Cardio | Durée | 1 min | — |  | stair climber, stairmaster, stepper | `stair-climber` |
| Air bike | Quadriceps, Épaules | Appareil cardio | Cardio | Durée | 1 min | — |  | assault bike, air bike, echo bike | `air-bike` |
| SkiErg | Dos, Triceps | Appareil cardio | Cardio | Durée | 1 min | — |  | ski erg | `ski-erg` |
| Corde à sauter | Mollets | Autre | Cardio | Durée | 1 min | — |  | jump rope, skipping | `jump-rope` |
| Battle ropes | Épaules, Abdominaux | Autre | Cardio | Durée | 1 min | — |  | battle rope, cordes ondulatoires | `battle-ropes` |
| Mountain climbers | Abdominaux, Épaules | Poids du corps | Cardio | Durée | 1 min | — |  | mountain climber | `mountain-climbers` |
| Jumping jacks | Mollets, Épaules | Poids du corps | Cardio | Durée | 1 min | — |  | jumping jack | `jumping-jacks` |
| Montées de genoux | Quadriceps | Poids du corps | Cardio | Durée | 1 min | — |  | high knees | `high-knees` |

