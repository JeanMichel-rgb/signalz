# Variables et fonctions partagées par les scripts (à charger avec « source »)
RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE="$RACINE/Signal-Desktop"          # copie de travail, pour modifier le code
VERSIONS="$RACINE/versions"              # versions compilées ; « actuelle » = celle utilisée
PATCH="$RACINE/patches/signalz.patch"
REGLES="${REGLES:-$RACINE/regles}"                  # cas de test communs au PC et à Android
VERSION="$(cat "$RACINE/VERSION_SIGNAL")" # version sur laquelle le patch a été écrit
MOLLY="${MOLLY:-$RACINE/Molly}"                    # copie de travail Android
VERSION_MOLLY="${VERSION_MOLLY:-$(cat "$RACINE/VERSION_MOLLY")}"
PATCH_ANDROID="${PATCH_ANDROID:-$RACINE/patches/android.patch}"
APK="${APK:-$RACINE/versions/signalz.apk}"
DEPOT=JeanMichel-rgb/signalz
APPLI_ANDROID=io.github.jeanmichelrgb.signalz
DEPOT_MOLLY=https://github.com/mollyim/mollyim-android.git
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

# Empreinte de ce que la version Android doit suivre : le patch PC et les règles communes
empreinte_pc() { cat "$PATCH" "$REGLES"/*.json | sha256sum | cut -d' ' -f1; }

# Index de la dernière release, lu aussi par le téléphone ; « {} » si elle n'en a pas
index_publie() {
  local fichier code
  fichier="$(mktemp)"
  code="$(curl -sSL --max-time 60 -o "$fichier" -w '%{http_code}' "https://github.com/$DEPOT/releases/latest/download/index-v1.json")" || code=000
  case "$code" in
    200) cat "$fichier" ;;
    404) echo '{}' ;;
    *) echo "Index publié illisible (réponse $code)" >&2; rm -f "$fichier"; return 1 ;;
  esac
  rm -f "$fichier"
}
# Numéro interne (versionCode) et version de Molly du dernier APK publié
code_publie() { jq -r '.apps[0].suggestedVersionCode // 0' <<< "$1"; }
molly_publiee() { jq -r --arg a "$APPLI_ANDROID" '.packages[$a][0].versionName // "" | sub(".*Molly "; "")' <<< "$1"; }

# Gradle dans la copie de Molly, avec notre nom et notre identifiant d'appli
gradle_molly() {
  (
    cd "$MOLLY"
    export JAVA_HOME="$RACINE/outils/jdk-21" ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
    # Mémoire limitée (Molly demande 12 Go) et rendue après une minute, pour laisser le PC utilisable
    nice -n 15 ./gradlew --max-workers=6 -Dorg.gradle.daemon.idletimeout=60000 \
      '-Dorg.gradle.jvmargs=-Xmx6g -XX:+UseParallelGC' -Pkotlin.daemon.jvmargs=-Xmx4g \
      -PbaseAppTitle=Signalz -PbaseAppFileName=Signalz \
      -PbasePackageId="$APPLI_ANDROID" -PbuildVariants=prodWebsite "$@"
  )
}
