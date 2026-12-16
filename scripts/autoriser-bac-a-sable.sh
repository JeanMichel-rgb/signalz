#!/usr/bin/env bash
# Ubuntu bloque le bac à sable d'Electron tant que chrome-sandbox n'appartient pas à root.
# La copie autorisée est rangée dans outils/ et sert à toutes les versions.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
if [ ! -t 0 ]; then
  export SUDO_ASKPASS="${SUDO_ASKPASS:-$HOME/.local/bin/askpass}"
  [ -x "$SUDO_ASKPASS" ] || { echo "Pas de terminal ni de $SUDO_ASKPASS : voir Prérequis de PROTOCOLES.md" >&2; exit 1; }
  sudo() { command sudo -A "$@"; }
fi
dossier="$VERSIONS/actuelle"; [ -d "$dossier" ] || dossier="$SOURCE"
mkdir -p "$(dirname "$BAC")"
livre="$dossier/node_modules/electron/dist/chrome-sandbox"
[ -e "$livre" ] || livre="$livre.origine"
sudo install -o root -g root -m 4755 "$livre" "$BAC"
echo "Autorisé : $BAC"
