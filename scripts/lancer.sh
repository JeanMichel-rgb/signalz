#!/usr/bin/env bash
# Lance la version modifiée avec son propre profil (~/.config/Signal-signalz).
# lancer.sh --dev : lance la copie de travail Signal-Desktop/.
set -euo pipefail
source "$(dirname "$0")/commun.sh"

dossier="$SOURCE"
if [ "${1:-}" = "--dev" ]; then
  shift
elif [ -d "$VERSIONS/actuelle" ]; then
  dossier="$(realpath "$VERSIONS/actuelle")"
fi
if [ "$(stat -c '%u %a' "$BAC" 2>/dev/null)" != "0 4755" ]; then
  echo "Bac à sable d'Electron pas encore autorisé. Lancer une fois : scripts/autoriser-bac-a-sable.sh" >&2
  exit 1
fi
charger_outils "$dossier"

cd "$dossier"
# En production, Signal ignore NODE_CONFIG : on complète le fichier que « generate » recrée
CONFIG_LOCALE=config/local-production.json PROFIL="${PROFIL:-signalz}" node -e '
  const fs = require("node:fs");
  const f = process.env.CONFIG_LOCALE;
  const config = JSON.parse(fs.readFileSync(f, "utf8"));
  config.storageProfile = process.env.PROFIL;
  config.updatesEnabled = false;
  fs.writeFileSync(f, JSON.stringify(config));
'
export NODE_ENV=production
# Electron n'utilise la copie autorisée que si la sienne est absente
livre=node_modules/electron/dist/chrome-sandbox
[ ! -e "$livre" ] || mv "$livre" "$livre.origine"
export CHROME_DEVEL_SANDBOX="$BAC"
exec ./node_modules/electron/dist/electron . "$@"
