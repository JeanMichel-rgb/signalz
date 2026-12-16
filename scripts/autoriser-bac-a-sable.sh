#!/usr/bin/env bash
# Ubuntu bloque le bac à sable d'Electron tant que chrome-sandbox n'appartient pas à root.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
if [ ! -t 0 ]; then
  export SUDO_ASKPASS="${SUDO_ASKPASS:-$HOME/.local/bin/askpass}"
  [ -x "$SUDO_ASKPASS" ] || { echo "Pas de terminal ni de $SUDO_ASKPASS : voir Prérequis de PROTOCOLES.md" >&2; exit 1; }
  sudo() { command sudo -A "$@"; }
fi
bac="$(realpath "$SOURCE/node_modules/electron/dist/chrome-sandbox")"
sudo sh -c 'chown root:root "$1" && chmod 4755 "$1"' sh "$bac"
echo "Autorisé : $bac"
