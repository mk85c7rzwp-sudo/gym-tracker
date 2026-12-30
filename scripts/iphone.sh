#!/usr/bin/env bash
# Met à jour GymTracker sur l'iPhone en une commande, sans ouvrir Xcode.
#
#   ./scripts/iphone.sh             récupère la dernière version, compile, signe, installe
#   ./scripts/iphone.sh --no-pull   réinstalle la version locale (renouvelle les 7 jours)
#
# Compte Apple gratuit : chaque installation est valable 7 jours. Relancer ce script
# (ou l'automatiser avec scripts/auto-refresh.sh) renouvelle l'app. Les séances sont conservées.
#
# Prérequis (une seule fois) : Xcode connecté à ton identifiant Apple (Settings > Accounts),
# l'iPhone appairé avec « Connect via network », `brew install xcodegen`.
# Variables facultatives : TEAM_ID (sinon détecté), DEVICE_ID (sinon premier iPhone appairé).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

BUNDLE_ID="com.teosuberbie.gymtracker"
BUILD_DIR="$ROOT/build/iphone"
LOG="$ROOT/build/iphone-build.log"
PULL=1
[[ "${1:-}" == "--no-pull" ]] && PULL=0

step() { printf '\n▸ %s\n' "$1"; }
fail() { printf '\n✗ %s\n' "$1" >&2; exit 1; }

for tool in xcodebuild xcrun git; do
  command -v "$tool" >/dev/null 2>&1 || fail "$tool introuvable : installe Xcode."
done
command -v xcodegen >/dev/null 2>&1 || fail "XcodeGen introuvable : brew install xcodegen"
command -v python3 >/dev/null 2>&1 || fail "python3 introuvable : xcode-select --install"

if [[ $PULL -eq 1 ]]; then
  step "Récupération de la dernière version"
  git pull --ff-only || fail "git pull impossible (modifications locales ?). Lance : git status"
fi

step "Génération du projet"
xcodegen generate --quiet

step "Équipe de signature"
TEAM_ID="${TEAM_ID:-}"
if [[ -z "$TEAM_ID" ]]; then
  # Le Team ID est le champ OU du certificat « Apple Development » créé par Xcode.
  TEAM_ID="$(security find-certificate -c "Apple Development" -p 2>/dev/null \
    | openssl x509 -noout -subject 2>/dev/null \
    | sed -n 's/.*OU *= *\([A-Z0-9]\{10\}\).*/\1/p' | head -n 1)"
fi
[[ -n "$TEAM_ID" ]] || fail "Team ID introuvable. Ouvre Xcode une fois : Settings > Accounts > ton identifiant Apple > Manage Certificates > + > Apple Development. Ou lance : TEAM_ID=XXXXXXXXXX $0"
echo "Team ID : $TEAM_ID"

step "Compilation propre (journal : build/iphone-build.log)"
rm -rf "$BUILD_DIR"
mkdir -p "$(dirname "$LOG")"
if ! xcodebuild \
    -project GymTracker.xcodeproj \
    -scheme GymTracker \
    -configuration Release \
    -destination "generic/platform=iOS" \
    -derivedDataPath "$BUILD_DIR" \
    -allowProvisioningUpdates \
    DEVELOPMENT_TEAM="$TEAM_ID" \
    CODE_SIGN_STYLE=Automatic \
    build > "$LOG" 2>&1; then
  grep -E "error:" "$LOG" | sort -u | head -n 20 >&2 || true
  fail "La compilation a échoué. Envoie la fin de build/iphone-build.log."
fi
APP="$BUILD_DIR/Build/Products/Release-iphoneos/GymTracker.app"
[[ -d "$APP" ]] || fail "App compilée introuvable : $APP"
echo "OK"

step "Recherche de l'iPhone"
DEVICE_ID="${DEVICE_ID:-}"
if [[ -z "$DEVICE_ID" ]]; then
  DEVICES_JSON="$BUILD_DIR/devices.json"
  xcrun devicectl list devices --json-output "$DEVICES_JSON" >/dev/null 2>&1 || fail "Impossible de lister les appareils (xcrun devicectl)."
  DEVICE_ID="$(python3 - "$DEVICES_JSON" <<'PY'
import json, sys
devices = json.load(open(sys.argv[1])).get("result", {}).get("devices", [])
for d in devices:
    hw = d.get("hardwareProperties", {})
    conn = d.get("connectionProperties", {})
    if hw.get("platform") == "iOS" and hw.get("deviceType", "iPhone") == "iPhone" \
            and conn.get("pairingState") == "paired":
        print(d.get("identifier", ""))
        break
PY
)"
fi
if [[ -z "$DEVICE_ID" ]]; then
  xcrun devicectl list devices >&2 || true
  fail "Aucun iPhone appairé trouvé. Vérifie que l'iPhone est déverrouillé et sur le même Wi-Fi que le Mac."
fi
echo "Appareil : $DEVICE_ID"

step "Installation sur l'iPhone"
xcrun devicectl device install app --device "$DEVICE_ID" "$APP" \
  || fail "Installation refusée. Déverrouille l'iPhone, rapproche-le du Mac (même Wi-Fi) et relance."

step "Lancement"
xcrun devicectl device process launch --device "$DEVICE_ID" "$BUNDLE_ID" >/dev/null 2>&1 \
  || echo "(Lancement automatique impossible, ouvre l'app à la main : elle est installée.)"

printf '\n✓ GymTracker est à jour sur l%siPhone, valable 7 jours. Tes séances sont conservées.\n' "'"
