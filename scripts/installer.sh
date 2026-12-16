#!/usr/bin/env bash
# Prépare la copie de travail Signal-Desktop/ dans la version de VERSION_SIGNAL.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
if [ -d "$SOURCE" ] && [ "$(version_de "$SOURCE")" != "$VERSION" ]; then
  echo "Signal-Desktop/ est en $(version_de "$SOURCE"), pas en $VERSION : voir PROTOCOLES.md" >&2
  exit 1
fi
"$RACINE/scripts/construire.sh" "$VERSION" "$SOURCE"
echo "Compilé. Lancer avec scripts/lancer.sh"
