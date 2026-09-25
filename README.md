# GymTracker

Application iPhone native de suivi de musculation, conçue pour être utilisée **pendant la séance** :
une main, gros boutons, quasiment aucun clavier, chrono de repos automatique, haptics.

- iPhone uniquement · iOS 18+
- SwiftUI · SwiftData · MVVM
- 100 % local : pas de compte, pas de serveur, pas de synchronisation cloud
- Bibliothèque intégrée de 281 exercices ([liste](docs/EXERCISE_LIBRARY.md)) + exercices personnalisés
- Logique métier isolée dans le package Swift **GymCore**, testable sans Xcode

Architecture, modèle de données, bibliothèque, wireframes et plan : [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md).

## Première compilation

Prérequis : un Mac avec Xcode 16 ou plus récent, et [XcodeGen](https://github.com/yonaskolb/XcodeGen)
(`brew install xcodegen`).

```bash
./scripts/bootstrap.sh     # lance les tests de GymCore puis génère GymTracker.xcodeproj
open GymTracker.xcodeproj
```

Dans Xcode :

1. Cible `GymTracker` → *Signing & Capabilities* → choisir votre équipe. Changer le bundle identifier
   (`com.gymtracker.app`) s'il est déjà pris.
2. Choisir un simulateur iPhone ou votre iPhone, puis *Run* (⌘R).
3. *Product → Test* (⌘U) lance les tests SwiftData de l'app.

`GymTracker.xcodeproj` est généré à partir de `project.yml` et n'est pas versionné : après un ajout ou
une suppression de fichier, relancer `xcodegen generate`.

## Tests

| Commande | Portée | Où |
|---|---|---|
| `cd Packages/GymCore && swift test` | logique pure et bibliothèque d'exercices | macOS ou Linux |
| ⌘U dans Xcode | services SwiftData, seed versionné, gestion de la bibliothèque | simulateur iOS |

## État du code

- **GymCore** compile et ses 45 tests passent (Swift 6.1, Linux).
- **Modèles, services, ViewModels et tests de l'app** : typés sans erreur avec des stubs SwiftData
  hors d'Xcode. Ils n'ont pas encore tourné avec le vrai SwiftData.
- **Vues SwiftUI** : syntaxe vérifiée, jamais compilées (impossible sans Xcode). Il faut s'attendre à
  quelques corrections au premier build.

## Bibliothèque d'exercices

- Ajouter ou corriger un exercice intégré : modifier `Packages/GymCore/Sources/GymCore/Library/ExerciseCatalog+*.swift`,
  incrémenter `ExerciseCatalog.version`, puis lancer `python3 scripts/generate_library_doc.py`.
- Ne jamais changer ni réutiliser un identifiant publié, ne jamais retirer une définition.
- Les tests de GymCore vérifient l'unicité des identifiants et des noms, la couverture de chaque muscle,
  équipement et catégorie, et la cohérence des valeurs par défaut.
