#!/usr/bin/env bash
# Compile la version Android et vérifie qu'elle suit les règles communes avec le PC.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
# --rerun : Gradle ne voit pas que les règles, hors de Molly/, ont changé
SIGNALZ_RULES="$REGLES" gradle_molly :app:testProdWebsiteDebugUnitTest --rerun --tests '*.seenby.*' --tests '*.conversation.v2.tabs.*'
