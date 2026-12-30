#!/usr/bin/env bash
# Renouvelle automatiquement GymTracker sur l'iPhone, chaque jour, depuis le Mac (compte Apple gratuit).
#
#   ./scripts/auto-refresh.sh on       active (tous les jours à 13 h et 21 h, Mac allumé et session ouverte)
#   ./scripts/auto-refresh.sh off      désactive
#   ./scripts/auto-refresh.sh status   état et dernier journal
#
# Chaque passage réinstalle la version locale (scripts/iphone.sh --no-pull) : l'app repart pour 7 jours.
# Si l'iPhone n'est pas joignable (autre réseau, verrouillé), le passage échoue sans conséquence et
# le suivant réessaie. Il suffit d'une réussite par semaine. Les séances sont conservées.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LABEL="com.teosuberbie.gymtracker.refresh"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG="$ROOT/build/auto-refresh.log"

case "${1:-}" in
  on)
    mkdir -p "$HOME/Library/LaunchAgents" "$ROOT/build"
    cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>-lc</string>
    <string>date; "$ROOT/scripts/iphone.sh" --no-pull</string>
  </array>
  <key>StartCalendarInterval</key>
  <array>
    <dict><key>Hour</key><integer>13</integer><key>Minute</key><integer>0</integer></dict>
    <dict><key>Hour</key><integer>21</integer><key>Minute</key><integer>0</integer></dict>
  </array>
  <key>StandardOutPath</key><string>$LOG</string>
  <key>StandardErrorPath</key><string>$LOG</string>
</dict>
</plist>
EOF
    launchctl unload "$PLIST" 2>/dev/null || true
    launchctl load "$PLIST"
    echo "✓ Renouvellement automatique activé (13 h et 21 h). Journal : build/auto-refresh.log"
    ;;
  off)
    launchctl unload "$PLIST" 2>/dev/null || true
    rm -f "$PLIST"
    echo "✓ Renouvellement automatique désactivé."
    ;;
  status)
    if [[ -f "$PLIST" ]]; then echo "Activé ($PLIST)"; else echo "Désactivé"; fi
    if [[ -f "$LOG" ]]; then echo "--- fin du journal ---"; tail -n 15 "$LOG"; fi
    ;;
  *)
    echo "Usage : $0 on | off | status" >&2
    exit 1
    ;;
esac
