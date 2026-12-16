#!/usr/bin/env bash
# Télécharge Signal Desktop (version de VERSION_SIGNAL), applique le patch et compile.
set -euo pipefail
source "$(dirname "$0")/commun.sh"

if [ ! -d "$SOURCE" ]; then
  git clone -q -c advice.detachedHead=false --depth 1 --branch "v$VERSION" \
    https://github.com/signalapp/Signal-Desktop.git "$SOURCE"
  git -C "$SOURCE" apply --index "$PATCH"
fi
presente="$(sed -n 's/^  "version": "\(.*\)",$/\1/p' "$SOURCE/package.json")"
if [ "$presente" != "$VERSION" ]; then
  echo "Signal-Desktop/ est en $presente, pas en $VERSION : voir « Mettre Signal à jour » dans PROTOCOLES.md" >&2
  exit 1
fi

# Signal exige ces versions exactes : on les garde dans le projet
node_voulu="$(cat "$SOURCE/.nvmrc")"
pnpm_voulu="$(sed -n '/"packageManager": {/,/}/s/.*"version": "\(.*\)".*/\1/p' "$SOURCE/package.json")"
mkdir -p "$RACINE/outils/runtime"
npm install --prefix "$RACINE/outils/runtime" --no-fund --no-audit \
  "node@$node_voulu" "pnpm@$pnpm_voulu"
hash -r

cd "$SOURCE"
pnpm install --frozen-lockfile
pnpm run generate
pnpm run build:rolldown:prod
echo "Compilé. Lancer avec scripts/lancer.sh"
