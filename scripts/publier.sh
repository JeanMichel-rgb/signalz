#!/usr/bin/env bash
# publier.sh vX.Y.Z [options de gh release create] : publie versions/signalz.apk sur GitHub, avec l'index
# (numéro interne et version de Molly) que lisent construire-android.sh et mettre-a-jour-android.sh. Toujours le joindre.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
tag="${1:?Donner le tag, par exemple v0.7.0}"
shift
outils_sdk="${ANDROID_HOME:-$HOME/Android/Sdk}/build-tools/36.0.0"
PATH="$RACINE/outils/jdk-21/bin:$PATH" "$outils_sdk/apksigner" verify "$APK"
infos="$("$outils_sdk/aapt2" dump badging "$APK" | sed -n 1p)"
code="$(sed -n "s/.* versionCode='\([0-9]*\)'.*/\1/p" <<< "$infos")"
molly="$(sed -n "s/.* versionName='\([^']*\)'.*/\1/p" <<< "$infos")"
grep -q "name='$APPLI_ANDROID'" <<< "$infos" || { echo "Mauvaise appli : $infos" >&2; exit 1; }
publie="$(code_publie "$(index_publie)")"
[ "$code" -gt "$publie" ] || { echo "Numéro interne $code déjà publié ($publie) : relancer scripts/construire-android.sh" >&2; exit 1; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp "$APK" "$tmp/signalz.apk"
version="${tag#v}"
jq -n --arg a "$APPLI_ANDROID" --argjson code "$code" --arg nom "Signalz ${version%%-molly*}, Molly $molly" \
  --arg hash "$(sha256sum "$tmp/signalz.apk" | cut -d' ' -f1)" \
  '{apps: [{packageName: $a, suggestedVersionCode: $code}],
    packages: {($a): [{versionCode: $code, versionName: $nom, apkName: "signalz.apk", hash: $hash}]}}' > "$tmp/index-v1.json"
gh release create "$tag" --repo "$DEPOT" "$@" "$tmp/signalz.apk#signalz-$version.apk" "$tmp/index-v1.json"
