#!/usr/bin/env bash
# Enregistre les modifications de Signal-Desktop/ et de Molly/ dans patches/.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
exporter() {
  [ -d "$1" ] || return 0
  git -C "$1" add -A
  git -C "$1" diff --cached --binary > "$2"
  git -C "$1" diff --cached --stat
}
exporter "$SOURCE" "$PATCH"
exporter "$MOLLY" "$PATCH_ANDROID"
"$RACINE/scripts/verifier-accord.sh" || true
