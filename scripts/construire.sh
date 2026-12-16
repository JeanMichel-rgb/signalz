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
  # Icône et identité à part ; pas dans la copie de travail, sinon elles iraient dans le patch
  if [ "$dossier" != "$SOURCE" ]; then
    sed -i 's/^  "desktopName": ".*"/  "desktopName": "signal-vu-par.desktop"/' "$dossier/package.json"
    # Laisse au Signal officiel l'ouverture des liens sgnl:// et signalcaptcha://
    sed -i "/^ *app\.setAsDefaultProtocolClient('[a-z]*');$/d" "$dossier/app/main.main.ts"
    # Une icône ratée ne doit pas bloquer une mise à jour
    python3 "$RACINE/scripts/icones.py" "$dossier" || echo "Icônes laissées en bleu" >&2
  fi
fi
charger_outils "$dossier"
cd "$dossier"
pnpm install --frozen-lockfile
# Sinon Electron ne se télécharge qu'à la première utilisation
[ -x node_modules/electron/dist/electron ] || node node_modules/electron/install.js
pnpm run generate
pnpm run build:rolldown:prod
