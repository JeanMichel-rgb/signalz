#!/usr/bin/env bash
# accorder.sh "NOTE" : exporte la version Android, la teste, puis déclare qu'elle suit le PC.
# NOTE dit ce qui a été adapté côté Android, ou pourquoi il n'y avait rien à faire.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
note="${1:?Dire ce qui a été adapté côté Android}"
empreinte="$(empreinte_pc)"
"$RACINE/scripts/exporter-patch.sh"
[ "$(empreinte_pc)" = "$empreinte" ] || echo "Le patch PC n'était pas à jour : il vient d'être exporté."
empreinte="$(empreinte_pc)"
"$RACINE/scripts/tester-android.sh"
printf '# Écrit par scripts/accorder.sh, ne pas modifier à la main\npc: %s\nnote: %s\n' "$empreinte" "$note" > "$RACINE/ACCORD"
echo "Versions PC et Android accordées."
