# GymTracker

Application iPhone native de suivi de musculation, conçue pour être utilisée **pendant la séance** :
une main, gros boutons, quasiment aucun clavier, chrono de repos automatique, haptics.

- SwiftUI · SwiftData · MVVM · 100 % local / offline
- iOS 18+ · extension Apple Watch (watchOS 11+) via WatchConnectivity
- Logique métier isolée dans le package Swift **GymCore** (testé, partagé iPhone / montre)

Architecture, modèle de données, wireframes, structure et plan : [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Lancer le projet

Prérequis : Xcode 16 ou plus récent, [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
xcodegen generate          # génère GymTracker.xcodeproj à partir de project.yml
open GymTracker.xcodeproj
```

1. Dans *Signing & Capabilities*, choisir votre équipe pour les cibles `GymTracker` et `GymTrackerWatch`
   (ou renseigner `DEVELOPMENT_TEAM` dans `project.yml`), et adapter les bundle identifiers si besoin.
2. Lancer le schéma `GymTracker` sur un iPhone ou un simulateur.
3. L'app montre est déclarée comme dépendance de l'app iPhone. Si elle n'apparaît pas dans
   *Build Phases → Embed Watch Content* après génération, l'y ajouter manuellement.

## Tests

```bash
# Logique pure (macOS ou Linux, sans Xcode)
cd Packages/GymCore && swift test

# Services SwiftData (conteneur en mémoire)
xcodebuild test -project GymTracker.xcodeproj -scheme GymTracker \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Fonctionnalités V1

| Domaine | Contenu |
|---|---|
| Exercices | Création sans clavier (sauf le nom) : muscle principal, secondaires, repos (30 s → 4 min), incrément de charge, notes. Archivage sans perte d'historique. |
| Séance | Démarrage en un tap, ajout d'exercices via filtres par muscle, dernière performance affichée immédiatement, valeurs pré-remplies. |
| Saisie | Steppers `[−] 8 [+]` et `[−] 80 kg [+]` avec appui long accéléré, validation en un tap, séries planifiées, modification / suppression / réordonnancement. |
| Repos | Démarrage automatique à la validation, ±15 s, pause, passer ; vibration à la fin ; notification locale en arrière-plan ; persisté si l'app est fermée. |
| Records | Charge max, 1RM estimé (Epley), volume par série ; bannière et haptique dédiés. |
| Historique | Séances groupées par mois, détail : durée, exercices, séries, reps, charges, volume total. Renommage, suppression. |
| Statistiques | Charge max, meilleure série, 1RM estimé, volume par exercice ; volume par séance, moyennes. |
| Apple Watch | Exercice en cours, chrono, vibration de fin, valider une série, exercice suivant. |

## État du code

Le code a été écrit dans un environnement Linux sans Xcode ni compilateur Swift : la syntaxe de tous les
fichiers a été vérifiée, mais **la compilation et les tests n'ont pas encore été exécutés**. La première
étape sur un Mac est donc `swift test` dans `Packages/GymCore`, puis un build Xcode, et corriger
les éventuelles erreurs de typage.

## Suite prévue

Live Activity / Dynamic Island pour le chrono, widgets, icône d'app, localisation anglaise,
export CSV, synchronisation iCloud, HealthKit, tests UI.
