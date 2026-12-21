#!/usr/bin/env bash
# Prépare la copie de travail Molly/ dans la version de VERSION_MOLLY, et les outils Android.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
jdk="$RACINE/outils/jdk-21" sdk="${ANDROID_HOME:-$HOME/Android/Sdk}"

if [ ! -x "$jdk/bin/javac" ]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  infos="$(curl -fsS 'https://api.adoptium.net/v3/assets/latest/21/hotspot?architecture=x64&image_type=jdk&os=linux&vendor=eclipse')"
  curl -fsSL "$(jq -r '.[0].binary.package.link' <<< "$infos")" -o "$tmp/jdk.tgz"
  echo "$(jq -r '.[0].binary.package.checksum' <<< "$infos")  $tmp/jdk.tgz" | sha256sum -c --quiet
  mkdir -p "$jdk"
  tar xzf "$tmp/jdk.tgz" -C "$jdk" --strip-components=1
fi

if [ ! -d "$MOLLY" ]; then
  git clone -q -c advice.detachedHead=false --depth 1 --branch "v$VERSION_MOLLY" "$DEPOT_MOLLY" "$MOLLY"
  git -C "$MOLLY" apply --index "$PATCH_ANDROID"
fi

# Versions exigées par Molly
lire() { sed -n "s/^$1 = \"\([^\"]*\)\".*/\1/p" "$MOLLY/gradle/libs.versions.toml"; }
JAVA_HOME="$jdk" "$sdk/cmdline-tools/latest/bin/sdkmanager" --sdk_root="$sdk" \
  "platforms;android-$(lire compileSdk).0" "ndk;$(lire ndk)" "build-tools;$(lire buildTools)" < /dev/null
echo "Prêt. Compiler avec scripts/construire-android.sh"
