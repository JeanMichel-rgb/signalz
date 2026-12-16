#!/usr/bin/env bash
# Passe à la dernière version stable de Signal : télécharge, applique le patch, compile,
# teste, et ne bascule que si tout a réussi. Lancé chaque jour par systemd.
set -uo pipefail
source "$(dirname "$0")/commun.sh"
JOURNAL="$VERSIONS/mise-a-jour.log"
mkdir -p "$VERSIONS"

exec 9> "$VERSIONS/.verrou"
flock -n 9 || { echo "Une mise à jour est déjà en cours."; exit 0; }

prevenir() {
  echo "$1 : $2"
  notify-send -a "Signalz" "$1" "$2" 2>/dev/null || true
}

actuelle=""
[ -d "$VERSIONS/actuelle" ] && actuelle="$(version_de "$VERSIONS/actuelle")"

# RECONSTRUIRE=1 : refaire la version actuelle avec le patch du moment
[ -z "${RECONSTRUIRE:-}" ] || CIBLE="${actuelle:?Aucune version à refaire}"
# CIBLE sert aux essais ; sinon, dernière version stable publiée par Signal
cible="${CIBLE:-}"
if [ -z "$cible" ]; then
  reponse="$(curl -fsS --max-time 30 https://api.github.com/repos/signalapp/Signal-Desktop/releases/latest)" \
    || { echo "Pas de réponse de GitHub, nouvel essai au prochain passage."; exit 0; }
  cible="$(sed -n 's/^ *"tag_name": *"v\([^"]*\)".*/\1/p' <<< "$reponse" | head -1)"
fi
[[ "$cible" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Numéro de version inattendu : « $cible »" >&2; exit 1; }

# Jamais de retour en arrière : la base de messages ne le supporte pas
if [ -z "${RECONSTRUIRE:-}" ] && [ -n "$actuelle" ] && [ "$(printf '%s\n%s\n' "$actuelle" "$cible" | sort -V | tail -1)" = "$actuelle" ]; then
  echo "À jour ($actuelle)."
  exit 0
fi

# Après 3 échecs sur la même version, attendre la suivante
echecs_fichier="$VERSIONS/.echecs-$cible"
echecs="$(cat "$echecs_fichier" 2>/dev/null || echo 0)"
if [ "$echecs" -ge 3 ] && [ -z "${FORCER:-}" ]; then
  echo "$cible a déjà échoué $echecs fois (FORCER=1 pour réessayer). Journal : $JOURNAL"
  exit 0
fi

echo "Mise à jour ${actuelle:-aucune} -> $cible, journal : $JOURNAL"
nouvelle="$VERSIONS/$cible"
# Dossier à part, car l'appli ouverte utilise peut-être l'actuel
[ -z "${RECONSTRUIRE:-}" ] || nouvelle="$nouvelle-$(date +%Y%m%d%H%M%S)"
rm -rf "$nouvelle"
if "$RACINE/scripts/construire.sh" "$cible" "$nouvelle" > "$JOURNAL" 2>&1 \
  && "$RACINE/scripts/tester.sh" "$nouvelle" >> "$JOURNAL" 2>&1; then
  ln -sfn "$(basename "$nouvelle")" "$VERSIONS/.actuelle" && mv -T "$VERSIONS/.actuelle" "$VERSIONS/actuelle" || exit 1
  rm -f "$VERSIONS"/.echecs-*
else
  rm -rf "$nouvelle"
  echo $((echecs + 1)) > "$echecs_fichier"
  [ "$echecs" -gt 0 ] || prevenir "Mise à jour $cible impossible" \
    "Tu gardes la version ${actuelle:-actuelle}, qui marche encore. Détails : $JOURNAL"
  exit 1
fi

# Supprimer les anciennes versions, sauf celle d'une appli encore ouverte
for dossier in "$VERSIONS"/[0-9]*; do
  [ "$dossier" = "$nouvelle" ] && continue
  pgrep -f "^$dossier/node_modules/" > /dev/null || rm -rf "$dossier"
done
prevenir "Signalz $cible est prêt" "Ferme et rouvre l'appli pour l'utiliser."
