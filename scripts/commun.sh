# Variables partagées par les scripts (à charger avec « source »)
RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$RACINE/Signal-Desktop"
PATCH="$RACINE/patches/vu-par.patch"
VERSION="$(cat "$RACINE/VERSION_SIGNAL")"
export PATH="$RACINE/outils/runtime/node_modules/.bin:$PATH"
