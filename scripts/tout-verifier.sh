#!/usr/bin/env bash
# tout-verifier.sh [NOM] : avant une release, enchaîne affichage Android, tests Android, APK et tests PC.
# S'arrête au premier échec. L'avancement s'affiche dans la barre d'état de Claude Code (voir PROTOCOLES.md).
set -uo pipefail
source "$(dirname "$0")/commun.sh"
JOURNAL="$VERSIONS/verification.log"
mkdir -p "$VERSIONS"
: > "$JOURNAL"

# Barre d'avancement (règle commune à tous les projets : ~/.claude/CLAUDE.md). Elle compte des lignes : chaque
# étape en écrit autant que sa durée habituelle en minutes, d'où l'heure de fin.
faits="$VERSIONS/verification-avancement.log"
suivi="$HOME/.claude/progres/$(basename "$RACINE")/verification"
: > "$faits"
mkdir -p "$(dirname "$suivi")"
printf 'NOM="Vérification avant sortie%s"\nFICHIERS="%s"\nMOTIF=fait\nTOTAL=20\nDEBUT=%s\n' \
  "${1:+ ($1)}" "$faits" "$(date +%s)" > "$suivi"

etape() {
  local minutes="$1" nom="$2"
  shift 2
  echo "=== $nom" >> "$JOURNAL"
  if ! "$@" >> "$JOURNAL" 2>&1; then
    echo "ÉCHEC : $nom. Journal : $JOURNAL" >&2
    tail -40 "$JOURNAL" >&2
    rm -f "$suivi"
    exit 1
  fi
  for ((i = 0; i < minutes; i++)); do echo fait; done >> "$faits"
  echo "OK : $nom"
}
etape 4 "affichage Android" "$RACINE/scripts/tester-affichage-android.sh"
etape 2 "tests Android" "$RACINE/scripts/tester-android.sh"
etape 10 "APK" "$RACINE/scripts/construire-android.sh"
etape 4 "tests PC" "$RACINE/scripts/tester.sh"
echo "Tout est bon. Une fois le résultat annoncé : rm $suivi"
