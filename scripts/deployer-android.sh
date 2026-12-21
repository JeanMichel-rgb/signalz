#!/usr/bin/env bash
# Installe versions/signalz.apk sur le téléphone branché (débogage USB activé).
# Les données sont gardées. ANDROID_SERIAL choisit l'appareil s'il y en a plusieurs.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
"${ANDROID_HOME:-$HOME/Android/Sdk}/platform-tools/adb" install -r "$APK"
