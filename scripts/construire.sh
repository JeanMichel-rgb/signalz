#!/usr/bin/env bash
# construire.sh VERSION DOSSIER : télécharge Signal, applique le patch et compile.
# Si DOSSIER existe déjà, recompile seulement.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
version="$1" dossier="$2"

if [ ! -d "$dossier" ]; then
  git clone -q -c advice.detachedHead=false --depth 1 --branch "v$version" "$DEPOT_SIGNAL" "$dossier"
  # La version d'origine du patch permet à git de le fusionner si le code a bougé
  if [ "$version" != "$VERSION" ]; then
    git -C "$dossier" fetch -q --depth 1 origin "refs/tags/v$VERSION:refs/tags/v$VERSION"
  fi
  git -C "$dossier" apply --3way --index "$PATCH"
fi
charger_outils "$dossier"
cd "$dossier"
pnpm install --frozen-lockfile
# Sinon Electron ne se télécharge qu'à la première utilisation
[ -x node_modules/electron/dist/electron ] || node node_modules/electron/install.js
pnpm run generate
pnpm run build:rolldown:prod
