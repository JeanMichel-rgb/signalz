#!/usr/bin/env bash
# Enregistre les modifications de Signal-Desktop/ dans patches/vu-par.patch.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
git -C "$SOURCE" add -A
git -C "$SOURCE" diff --cached --binary > "$PATCH"
git -C "$SOURCE" diff --cached --stat
