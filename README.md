# GymTracker

Suivi de musculation conçu pour être utilisé **pendant la séance** : une main, gros boutons,
quasiment aucun clavier.

## App web — à utiliser sur iPhone (gratuite, sans entretien)

**https://mk85c7rzwp-sudo.github.io/gym-tracker/**

Installation : ouvrir l'adresse dans **Safari** sur l'iPhone → bouton **Partager** → **Sur l'écran d'accueil**.
L'app s'ouvre ensuite en plein écran, fonctionne **hors ligne**, **n'expire jamais** et se met à jour toute
seule. Aucun Mac, aucun Xcode, aucun compte.

- Même parcours de séance que l'app iOS ([`docs/UX_SEANCE.md`](docs/UX_SEANCE.md)) : RIR, validation en un tap,
  série en préparation, colonne « précédent », annulation 4 s, repos manuel, répéter une séance.
- Mêmes 281 exercices (exportés de GymCore par `scripts/export_catalog_json.py`, vérifiés par un test).
- Données stockées uniquement sur l'iPhone (IndexedDB). **Réglages > Exporter une sauvegarde** de temps en temps.
- Différences avec l'app iOS : pas de notification de fin de repos quand l'iPhone est verrouillé (l'écran reste
  allumé pendant la séance et un son retentit à la fin du repos, app ouverte) ; pas de vibrations sur iPhone.

Développement (`web/`) :
```bash
cd web
npm install
npm run dev        # serveur local
npm test           # tests logique + parcours de séance (Vitest)
npm run e2e        # tests de bout en bout dans Chromium au format iPhone (Playwright)
```
Chaque modification poussée dans `web/` est testée puis publiée automatiquement par
`.github/workflows/pages.yml`.

## App iOS native (Xcode)

Application iPhone native, SwiftUI et SwiftData. Avec un compte Apple gratuit, elle doit être réinstallée
tous les 7 jours (voir plus bas) : l'app web ci-dessus évite cette contrainte.

- iPhone uniquement · iOS 18 minimum
- SwiftUI · SwiftData · MVVM
- 100 % local : pas de compte, pas de serveur, pas de synchronisation cloud
- Bibliothèque intégrée de **281 exercices** ([liste complète](docs/EXERCISE_LIBRARY.md)) + exercices personnalisés
- Logique métier isolée dans le package Swift **GymCore**, testable sans Xcode

Architecture, modèle de données, bibliothèque, wireframes et plan : [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).
Parcours de séance (référence UX) : [`docs/UX_SEANCE.md`](docs/UX_SEANCE.md).

## En séance

1. Les valeurs de la série suivante sont déjà préparées (charge, reps, RIR de la série précédente).
2. Ajuster avec − / + et les pastilles RIR (re-toucher une pastille efface le RIR).
3. **Valider** (bouton pleine largeur tout en bas) : la série est enregistrée, annulable 4 s.
4. **Démarrer le repos** quand on le souhaite : le chrono n'est jamais lancé automatiquement.
   Appui long sur le bandeau ou tap sur « Repos 3 min » dans l'en-tête : durée enregistrée sur l'exercice.
5. L'écran reste allumé pendant la séance (désactivable dans Réglages, roue dentée de l'onglet Séance).

## Mettre à jour l'iPhone sans ouvrir Xcode

Avec un compte Apple gratuit, l'app installée est valable 7 jours. Deux scripts évitent l'interface d'Xcode
et ses caches : ils utilisent directement les outils d'Apple (`xcodebuild`, `devicectl`).

**Une fois :**
1. Xcode : *Settings > Accounts*, identifiant Apple connecté (déjà fait si tu as lancé l'app sur l'iPhone).
2. iPhone branché en USB : *Window > Devices and Simulators*, sélectionner l'iPhone, cocher **Connect via network**.
3. `brew install xcodegen` (déjà fait si `./scripts/bootstrap.sh` fonctionne).

**Mettre à jour (nouvelle version + 7 jours de plus), iPhone déverrouillé sur le même Wi-Fi :**
```bash
./scripts/iphone.sh
```
Compilation propre à chaque fois (dossier `build/iphone` effacé), signature avec ton compte gratuit,
installation par Wi-Fi. Les séances sont conservées.

**Renouvellement automatique (plus besoin d'y penser) :**
```bash
./scripts/auto-refresh.sh on       # tous les jours à 13 h et 21 h, si le Mac est allumé
./scripts/auto-refresh.sh status   # état et dernier journal
./scripts/auto-refresh.sh off
```
Un passage réussi par semaine suffit ; s'il échoue (iPhone absent ou verrouillé), le suivant réessaie.

## Première compilation dans Xcode

Prérequis : un Mac avec **Xcode 16 ou plus récent** (Swift 6, SDK iOS 18) et
[XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
git clone <dépôt> && cd gym-tracker
git checkout claude/lucid-ramanujan-5ppr16
./scripts/bootstrap.sh          # 1. tests GymCore  2. génération de GymTracker.xcodeproj
open GymTracker.xcodeproj
```

Dans Xcode :

1. Sélectionner le projet → cible **GymTracker** → onglet *Signing & Capabilities* → cocher
   *Automatically manage signing* et choisir votre **Team** (un compte Apple gratuit suffit).
2. L'identifiant de l'app est `com.teosuberbie.gymtracker` (défini dans `project.yml`). S'il fallait le
   changer, modifier `PRODUCT_BUNDLE_IDENTIFIER` dans `project.yml`, puis relancer `xcodegen generate`.
   Le choix de la Team est à refaire après chaque `xcodegen generate` (tant que `DEVELOPMENT_TEAM` est vide).
3. Choisir le schéma **GymTracker** et un simulateur iPhone (ou votre iPhone), puis **⌘B** pour compiler.
4. **⌘R** pour lancer l'app. Au premier lancement, la bibliothèque de 281 exercices est installée.
5. **⌘U** pour lancer les 39 tests de l'app (SwiftData réel, stockage en mémoire).

`GymTracker.xcodeproj` et `GymTracker/Info.plist` sont générés à partir de `project.yml` et ne sont pas
versionnés : après un ajout ou une suppression de fichier, relancer `xcodegen generate`.

En cas d'erreur de compilation, copier le message complet d'Xcode (onglet *Issue navigator*, ⌘5) :
fichier, ligne et texte de l'erreur.

## Tests

| Commande | Ce qui est testé | Où |
|---|---|---|
| `cd Packages/GymCore && swift test` | logique pure, RIR, formats, règles de qualité de la bibliothèque (59 tests) | macOS ou Linux |
| ⌘U dans Xcode | services SwiftData, seed versionné, bibliothèque, déroulé d'une séance, repos, répéter une séance (39 tests) | simulateur iOS |
| `scripts/linux-check/run.sh` | vérification hors Xcode : voir ci-dessous | Linux ou macOS |

`scripts/linux-check/run.sh` sert à travailler sans Xcode. Il compile GymCore et lance ses tests, type tout le
code de l'app contre des stubs SwiftUI/SwiftData/Charts, puis exécute les 39 tests de l'app contre une
émulation en mémoire de SwiftData. Ces deux dernières étapes ne remplacent pas un build Xcode.

## État du code

| Partie | Niveau de vérification |
|---|---|
| GymCore (logique, bibliothèque) | **compilé et testé** avec Swift 6.1 : 59 tests réussis |
| Modèles, services, ViewModels | typés contre des stubs SwiftData ; 39 tests exécutés contre une émulation de SwiftData, tous réussis |
| Vues SwiftUI | typées contre un stub SwiftUI (cohérence avec nos propres types uniquement) ; syntaxe vérifiée |
| Build iOS réel, SwiftData réel, rendu des écrans | **compilé dans Xcode et vérifié sur simulateur iOS 26** (26/09/2026) ; reste à tester sur iPhone réel |

## Bibliothèque d'exercices

- Définitions : `Packages/GymCore/Sources/GymCore/Library/ExerciseCatalog+*.swift`.
- Après une modification : incrémenter `ExerciseCatalog.version`, relancer `swift test`, puis régénérer
  la documentation :
  `cd Packages/GymCore && swift run ExerciseLibraryDoc > ../../docs/EXERCISE_LIBRARY.md`.
- Ne jamais changer ni réutiliser un identifiant publié, ne jamais retirer une définition.
- Les tests de GymCore imposent : identifiants et noms uniques ; chaque muscle, équipement et catégorie
  couverts ; un exercice avec matériel de charge enregistre toujours une charge ; aucun exercice en
  durée seule avec du matériel de charge ; cardio et mobilité jamais forcés en « charge × reps » sans
  matériel ; temps de repos et incréments cohérents avec la catégorie et l'équipement ; un alias par exercice.
