#!/usr/bin/env bash
# Échoue si le PC a changé sans que la version Android ait suivi (voir accorder.sh).
set -euo pipefail
source "$(dirname "$0")/commun.sh"
if [ "$(sed -n 's/^pc: //p' "$RACINE/ACCORD" 2>/dev/null)" != "$(empreinte_pc)" ]; then
  echo "La version PC a changé : adapter Molly/ puis lancer scripts/accorder.sh \"ce qui a été fait côté Android\"" >&2
  exit 1
fi
