#!/usr/bin/env bash
# Compile et signe versions/signalz.apk.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
# Clé hors du dépôt. La perdre oblige à désinstaller l'appli, donc à réassocier le téléphone.
cles="${XDG_CONFIG_HOME:-$HOME/.config}/signalz"
if [ ! -f "$cles/signalz.jks" ]; then
  mkdir -p "$cles" && chmod 700 "$cles"
  (umask 077; head -c 24 /dev/urandom | base64 | tr -d '/+=\n' > "$cles/mot-de-passe")
  MDP="$(cat "$cles/mot-de-passe")" "$RACINE/outils/jdk-21/bin/keytool" -genkeypair \
    -keystore "$cles/signalz.jks" -storepass:env MDP -alias signalz -dname CN=Signalz \
    -keyalg RSA -keysize 4096 -validity 20000
  chmod 600 "$cles/signalz.jks"
fi
export CI_KEYSTORE_PATH="$cles/signalz.jks" CI_KEYSTORE_ALIAS=signalz
CI_KEYSTORE_PASSWORD="$(cat "$cles/mot-de-passe")"
export CI_KEYSTORE_PASSWORD
gradle_molly :app:assembleProdStoreRelease
mkdir -p "$(dirname "$APK")"
mapfile -t apks < <(find "$MOLLY/app/build/outputs/apk/prodStore/release" -name '*.apk')
[ "${#apks[@]}" = 1 ] || { echo "Un seul APK attendu : ${apks[*]}" >&2; exit 1; }
PATH="$RACINE/outils/jdk-21/bin:$PATH" "${ANDROID_HOME:-$HOME/Android/Sdk}/build-tools/36.0.0/apksigner" verify "${apks[0]}"
cp "${apks[0]}" "$APK"
echo "Prêt : $APK"
