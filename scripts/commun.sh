# Variables et fonctions partagées par les scripts (à charger avec « source »)
RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$RACINE/Signal-Desktop"          # copie de travail, pour modifier le code
VERSIONS="$RACINE/versions"              # versions compilées ; « actuelle » = celle utilisée
PATCH="$RACINE/patches/vu-par.patch"
VERSION="$(cat "$RACINE/VERSION_SIGNAL")" # version sur laquelle le patch a été écrit
DEPOT_SIGNAL=https://github.com/signalapp/Signal-Desktop.git
BAC="$RACINE/outils/bac-a-sable/chrome-sandbox"

version_de() { sed -n 's/^  "version": "\(.*\)",$/\1/p' "$1/package.json"; }

# Node et pnpm aux versions exactes exigées par la copie de Signal donnée
charger_outils() {
  local node pnpm dossier
  node="$(cat "$1/.nvmrc")"
  pnpm="$(sed -n '/"packageManager": {/,/}/s/.*"version": "\(.*\)".*/\1/p' "$1/package.json")"
  [ -n "$node" ] && [ -n "$pnpm" ] || { echo "Versions de Node ou pnpm introuvables" >&2; return 1; }
  dossier="$RACINE/outils/node-$node-pnpm-$pnpm"
  if [ ! -e "$dossier/complet" ]; then
    mkdir -p "$dossier"
    npm install --prefix "$dossier" --no-fund --no-audit "node@$node" "pnpm@$pnpm" || return 1
    touch "$dossier/complet"
  fi
  export PATH="$dossier/node_modules/.bin:$PATH"
  hash -r
}
