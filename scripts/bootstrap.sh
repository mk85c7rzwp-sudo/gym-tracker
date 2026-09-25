#!/usr/bin/env bash
# Prépare le projet Xcode : tests de la logique métier puis génération de GymTracker.xcodeproj.
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "XcodeGen est requis : brew install xcodegen" >&2
  exit 1
fi

echo "▸ Tests de GymCore"
(cd Packages/GymCore && swift test)

echo "▸ Génération du projet Xcode"
xcodegen generate

echo "✓ Ouvre GymTracker.xcodeproj, choisis ton équipe dans Signing & Capabilities, puis lance le schéma GymTracker."
