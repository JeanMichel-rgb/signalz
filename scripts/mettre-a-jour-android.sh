#!/usr/bin/env bash
# Quand Molly sort une version stable : applique le patch de la dernière release de Signalz, compile, teste,
# signe et publie l'APK. À installer à la main depuis la dernière release. Lancé chaque jour par systemd.
# Part de la release publiée, jamais du travail en cours. ESSAI=1 : tout faire sauf publier.
set -uo pipefail
source "$(dirname "$0")/commun.sh"
JOURNAL="$VERSIONS/mise-a-jour-android.log"
mkdir -p "$VERSIONS"

exec 9> "$VERSIONS/.verrou-android"
flock -n 9 || { echo "Une mise à jour Android est déjà en cours."; exit 0; }

prevenir() {
  echo "$1 : $2"
  notify-send -a "Signalz" "$1" "$2" 2>/dev/null || true
}

cible="${CIBLE:-}"
if [ -z "$cible" ]; then
  reponse="$(curl -fsS --max-time 30 https://api.github.com/repos/mollyim/mollyim-android/releases/latest)" \
    || { echo "Pas de réponse de GitHub, nouvel essai au prochain passage."; exit 0; }
  cible="$(jq -r '.tag_name | ltrimstr("v")' <<< "$reponse")"
fi
[[ "$cible" =~ ^[0-9]+\.[0-9]+\.[0-9]+-[0-9]+$ ]] || { echo "Numéro de version inattendu : « $cible »" >&2; exit 1; }

publie="$(index_publie)" || exit 0
actuelle="$(molly_publiee "$publie")"
[ -n "$actuelle" ] || { echo "La dernière release n'a pas d'index : publier d'abord avec scripts/publier.sh." >&2; exit 1; }
# Jamais de retour en arrière : la base de messages ne le supporte pas
if [ -z "${ESSAI:-}" ] && [ "$(printf '%s\n%s\n' "$actuelle" "$cible" | sort -V | tail -1)" = "$actuelle" ]; then
  echo "À jour (Molly $actuelle)."
  exit 0
fi

echecs_fichier="$VERSIONS/.echecs-android-$cible"
echecs="$(cat "$echecs_fichier" 2>/dev/null || echo 0)"
if [ "$echecs" -ge 3 ] && [ -z "${FORCER:-}" ]; then
  echo "Molly $cible a déjà échoué $echecs fois (FORCER=1 pour réessayer). Journal : $JOURNAL"
  exit 0
fi

echo "Android : Molly $actuelle -> $cible, journal : $JOURNAL"
travail="$VERSIONS/android-en-cours"
rm -rf "$travail"
mkdir -p "$travail"
trap 'rm -rf "$travail"' EXIT

fabriquer() (
  set -euo pipefail
  derniere="$(gh release view --repo "$DEPOT" --json tagName --jq .tagName)"
  base="${derniere%%-molly*}"
  git -C "$RACINE" fetch -q origin "refs/tags/$base:refs/tags/$base"
  # Patch et règles de cette release
  git -C "$RACINE" archive "$base" patches/android.patch regles | tar x -C "$travail"
  export MOLLY="$travail/Molly" VERSION_MOLLY="$cible" APK="$travail/signalz.apk"
  export PATCH_ANDROID="$travail/patches/android.patch" REGLES="$travail/regles"
  "$RACINE/scripts/installer-android.sh"
  "$RACINE/scripts/tester-android.sh"
  "$RACINE/scripts/construire-android.sh"
  [ -z "${ESSAI:-}" ] || { echo "Essai réussi, rien n'est publié."; exit 0; }
  "$RACINE/scripts/publier.sh" "$base-molly-$cible" --target "$(git -C "$RACINE" rev-parse "$base^{commit}")" \
    --notes "Signalz ${base#v} sur Molly $cible. Seule la version de Molly change."
)
fabriquer > "$JOURNAL" 2>&1
if [ $? = 0 ]; then
  rm -f "$VERSIONS"/.echecs-android-*
  [ -n "${ESSAI:-}" ] || prevenir "Signalz pour Android est prêt" "Molly $cible : à installer depuis github.com/$DEPOT/releases/latest"
else
  echo $((echecs + 1)) > "$echecs_fichier"
  [ "$echecs" -gt 0 ] || prevenir "Mise à jour Android impossible" "Molly $cible. Détails : $JOURNAL"
  exit 1
fi
