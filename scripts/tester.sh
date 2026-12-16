#!/usr/bin/env bash
# Types, lint, tests du calcul, puis test complet contre le faux serveur de Signal.
# Une fenêtre de test s'ouvre brièvement ; aucun vrai compte n'est utilisé.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
cd "$SOURCE"
FICHIERS=(ts/util/seenBy.std.ts ts/state/selectors/seenBy.dom.ts
  ts/state/smart/SeenByAvatars.dom.tsx ts/state/smart/TimelineItem.preload.tsx
  ts/test-node/util/seenBy_test.std.ts ts/test-mock/messaging/seen_by_test.node.ts)
pnpm run check:types
pnpm exec oxlint "${FICHIERS[@]}"
pnpm exec prettier --check "${FICHIERS[@]}"
# Sans bac à sable : tests locaux uniquement
export ELECTRON_DISABLE_SANDBOX=1
NODE_ENV=test NODE_OPTIONS='--import=tsx' LANG=en-us pnpm exec electron-mocha \
  --no-sandbox --timeout 10000 --extension ts,tsx,js,mjs \
  --file ts/test-node/setup.dom.ts ts/test-node/util/seenBy_test.std.ts
pnpm run build:rolldown:prod
LIBSIGNAL_TESTING=1 node scripts/mocha-separator.mjs \
  --require ts/test-mock/setup-ci.node.ts -- ts/test-mock/messaging/seen_by_test.node.ts
