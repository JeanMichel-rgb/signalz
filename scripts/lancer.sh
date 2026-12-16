#!/usr/bin/env bash
# Lance la version modifiée avec son propre profil (~/.config/Signal-vu-par).
set -euo pipefail
source "$(dirname "$0")/commun.sh"

bac="$SOURCE/node_modules/electron/dist/chrome-sandbox"
if [ "$(stat -c '%u %a' "$bac")" != "0 4755" ]; then
  echo "Bac à sable d'Electron pas encore autorisé. Lancer une fois : scripts/autoriser-bac-a-sable.sh" >&2
  exit 1
fi

cd "$SOURCE"
# En production, Signal ignore NODE_CONFIG : on complète le fichier que « generate » recrée
CONFIG_LOCALE=config/local-production.json PROFIL="${PROFIL:-vu-par}" node -e '
  const fs = require("node:fs");
  const f = process.env.CONFIG_LOCALE;
  const config = JSON.parse(fs.readFileSync(f, "utf8"));
  config.storageProfile = process.env.PROFIL;
  config.updatesEnabled = false;
  fs.writeFileSync(f, JSON.stringify(config));
'
export NODE_ENV=production
exec ./node_modules/electron/dist/electron . "$@"
