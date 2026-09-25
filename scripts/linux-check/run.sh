#!/usr/bin/env bash
# Vérification hors Xcode (Linux ou macOS sans simulateur). N'est PAS utilisé par l'app.
#
# 1. `swift test` sur GymCore (vrai compilateur, vrais tests).
# 2. Typage de TOUT le code de l'app iOS + tests contre des stubs SwiftUI / SwiftData / Charts.
#    Détecte les incohérences avec nos propres types ; ne valide pas l'usage exact des API Apple.
# 3. Exécution des tests SwiftData de l'app contre une émulation en mémoire de SwiftData
#    (relations inverses, règles de suppression, fetch). Ce n'est pas le vrai SwiftData.
#
# Usage : SWIFT_BIN_DIR=/chemin/vers/toolchain/usr/bin scripts/linux-check/run.sh
set -euo pipefail
R="$(cd "$(dirname "$0")/../.." && pwd)"
HERE="$R/scripts/linux-check"
W="${TMPDIR:-/tmp}/gymtracker-linux-check"
export PATH="${SWIFT_BIN_DIR:+$SWIFT_BIN_DIR:}$PATH"

rm -rf "$W" && mkdir -p "$W"
cp -r "$R/Packages/GymCore" "$W/GymCore"

echo "▸ 1/3 GymCore : swift test"
(cd "$W/GymCore" && swift test > "$W/core-tests.log" 2>&1 || true; grep -E "error:|warning:" "$W/core-tests.log" || true; grep -E "Executed [0-9]+ tests" "$W/core-tests.log" | tail -1)

echo "▸ 2/3 Typage de l'app iOS contre les stubs"
A="$W/App"; D="$A/Sources/AppCheck"; T="$A/Tests/AppCheckTests"
mkdir -p "$D" "$T" "$A/Sources/SwiftUI" "$A/Sources/Charts"
cp "$HERE/stubs/SwiftUI.swift" "$A/Sources/SwiftUI/"
cp "$HERE/stubs/Charts.swift" "$A/Sources/Charts/"
cp "$HERE/stubs/AppStubs.swift" "$HERE/stubs/FakeGraph.swift" "$D/"
cat > "$A/Package.swift" <<'PKG'
// swift-tools-version: 6.0
import PackageDescription
let package = Package(
    name: "AppCheck",
    dependencies: [.package(path: "../GymCore")],
    targets: [
        .target(name: "SwiftUI"),
        .target(name: "Charts", dependencies: ["SwiftUI"]),
        .target(name: "AppCheck", dependencies: [.product(name: "GymCore", package: "GymCore"), "SwiftUI", "Charts"]),
        .testTarget(name: "AppCheckTests", dependencies: ["AppCheck", .product(name: "GymCore", package: "GymCore")])
    ],
    swiftLanguageModes: [.v5]
)
PKG
# Fichiers exclus : point d'entrée @main, AppDelegate, UIKit / UserNotifications (remplacés par des stubs dans AppStubs.swift).
EXCLUDE=" GymTrackerApp.swift AppDelegate.swift HapticsService.swift NotificationService.swift ScreenAwakeService.swift "
find "$R/GymTracker" -name '*.swift' | while read -r f; do
  b=$(basename "$f"); case "$EXCLUDE" in *" $b "*) continue;; esac
  sed -E -e 's/^import SwiftData$//' -e 's/^@Model$/extension PersistentModel {}/' -e 's/^( *)@Relationship\(.*\)$//' "$f" > "$D/$b"
done
for f in "$D"/*.swift; do
  perl -0pi -e 's/extension PersistentModel \{\}\nfinal class (\w+) \{/final class $1: PersistentModel {/g; s/\n#Preview \{.*\z/\n/s' "$f"
done
# Relations inverses de l'émulation (SwiftData les maintient automatiquement).
inv() { perl -0pi -e "s/\\Q$2\\E\\n/$2 { didSet { if oldValue !== $3 { $4 } } }\\n/" "$D/$1"; }
inv WorkoutExercise.swift "    var session: WorkoutSession?" session 'oldValue?.entries.removeAll { \$0 === self }; if let n = session, !n.entries.contains(where: { \$0 === self }) { n.entries.append(self) }'
inv WorkoutExercise.swift "    var exercise: Exercise?" exercise 'oldValue?.entries.removeAll { \$0 === self }; if let n = exercise, !n.entries.contains(where: { \$0 === self }) { n.entries.append(self) }'
inv ExerciseSet.swift "    var entry: WorkoutExercise?" entry 'oldValue?.sets.removeAll { \$0 === self }; if let n = entry, !n.sets.contains(where: { \$0 === self }) { n.sets.append(self) }'
inv PersonalRecord.swift "    var exercise: Exercise?" exercise 'oldValue?.personalRecords.removeAll { \$0 === self }; if let n = exercise, !n.personalRecords.contains(where: { \$0 === self }) { n.personalRecords.append(self) }'
inv RestTimer.swift "    var session: WorkoutSession?" session 'if oldValue?.restTimer === self { oldValue?.restTimer = nil }; if let n = session, n.restTimer !== self { n.restTimer = self }'
for f in "$R/GymTrackerTests"/*.swift; do
  sed -E -e 's/^import SwiftData$//' -e 's/@testable import GymTracker/@testable import AppCheck/' "$f" > "$T/$(basename "$f")"
done
# XCTest Linux ne gère pas les classes de test @MainActor : méthodes @MainActor async.
for f in "$T"/*Tests.swift; do
  perl -0pi -e 's/\@MainActor\nfinal class/final class/; s/\n    func (test\w+)\(\) throws \{/\n    \@MainActor func $1() async throws {/g; s/\n    func (test\w+)\(\) \{/\n    \@MainActor func $1() async {/g; s/\n    override func (setUp|tearDown)\(\) async throws/\n    \@MainActor override func $1() async throws/g; s/\n    private func (\w+)/\n    \@MainActor private func $1/g' "$f"
done
(cd "$A" && swift build --build-tests 2>&1 | grep -E "error:|warning:|Build complete" | grep -v "/Sources/SwiftUI/\|/Sources/Charts/" | sort -u)

echo "▸ 3/3 Tests SwiftData de l'app contre l'émulation"
# Foundation Linux ne sait pas évaluer #Predicate sur des classes : closure équivalente.
perl -pi -e 's/#Predicate(<[^>]+>)? \{/FakePredicate$1 {/g' "$D"/*.swift "$T"/*.swift
(cd "$A" && swift test -Xswiftc -DFAKE_PREDICATE > "$W/app-tests.log" 2>&1 || true; grep -E "error:" "$W/app-tests.log" || true; grep -E "Executed [0-9]+ tests" "$W/app-tests.log" | tail -1)
