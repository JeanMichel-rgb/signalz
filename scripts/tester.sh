#!/usr/bin/env bash
# tester.sh [DOSSIER] : types, tests du calcul, puis test complet contre le faux serveur
# de Signal, sans fenêtre visible. Aucun vrai compte n'est utilisé.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
dossier="$(realpath "${1:-$SOURCE}")"
charger_outils "$dossier"
cd "$dossier"
# Types des textes : un texte ajouté au patch n'existe qu'après cette génération
pnpm run build:icu-types
pnpm run check:types
if [ "$dossier" = "$SOURCE" ]; then
  # Style : seulement pour la copie de travail, les règles de Signal changent
  mapfile -t fichiers < <(sed -n 's#^+++ b/##p' "$PATCH")
  pnpm exec oxlint "${fichiers[@]}"
  pnpm exec prettier --check "${fichiers[@]}"
fi

# Electron sans fenêtre, et sans bac à sable : tests locaux uniquement
electron="$dossier/node_modules/electron/dist/electron"
enveloppe="$(mktemp -d)"
trap 'rm -rf "$enveloppe"' EXIT
printf '#!/bin/sh\nexec "%s" --ozone-platform=headless --ozone-override-screen-size=1600,1200 --no-sandbox "$@"\n' "$electron" > "$enveloppe/electron"
chmod +x "$enveloppe/electron"
export ELECTRON_OVERRIDE_DIST_PATH="$enveloppe"

# Ce fichier change de nom selon les versions de Signal
preparation="$(grep -o 'ts/test-node/setup[^ ]*' package.json | head -1)"
SIGNALZ_RULES="$REGLES" NODE_ENV=test NODE_OPTIONS='--import=tsx' LANG=en-us timeout 120 pnpm exec electron-mocha \
  --timeout 10000 --extension ts,tsx,js,mjs \
  --file "$preparation" ts/test-node/util/seenBy_test.node.ts ts/test-node/util/conversationTabs_test.node.ts
# Les classes Tailwind ne sont générées qu'à partir du code : à refaire après un changement
pnpm run build:styles:prod
pnpm run build:rolldown:prod
# Lui aussi change de nom (.mjs, puis .mts en 8.39)
separateur="$(grep -o 'scripts/mocha-separator[^ ]*' package.json | head -1)"
LIBSIGNAL_TESTING=1 timeout 300 node "$separateur" \
  --require ts/test-mock/setup-ci.node.ts -- ts/test-mock/messaging/seen_by_test.node.ts ts/test-mock/messaging/conversation_tabs_test.node.ts \
  ts/test-mock/messaging/local_photo_test.node.ts
# La copie de travail n'est bonne que si la version Android suit
[ "$dossier" != "$SOURCE" ] || "$RACINE/scripts/verifier-accord.sh"
