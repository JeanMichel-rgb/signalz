#!/usr/bin/env bash
# tester-affichage-android.sh [DOSSIER] : ouvre de fausses conversations dans un émulateur sans fenêtre
# et vérifie les photos et les onglets à l'écran. Captures copiées dans DOSSIER. Aucun compte utilisé.
# AVD choisit l'émulateur (par défaut le premier trouvé) ; son contenu n'est pas modifié.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
sdk="${ANDROID_HOME:-$HOME/Android/Sdk}"
appli=io.github.jeanmichelrgb.signalz
tests=org.thoughtcrime.securesms.conversation.v2
seen_by=$tests.seenby.SeenByInstrumentationTest
photos=org.thoughtcrime.securesms.contacts.avatars.LocalPhotosInstrumentationTest
# Toujours cet émulateur-là : le test efface les données de l'appli
port=5580
adb() { "$sdk/platform-tools/adb" -s "emulator-$port" "$@"; }
if adb get-state > /dev/null 2>&1; then echo "emulator-$port tourne déjà" >&2; exit 1; fi

gradle_molly -I "$RACINE/scripts/test-affichage.gradle" :app:assembleProdWebsiteDebug :app:assembleProdWebsiteDebugAndroidTest
# Gradle et l'émulateur ne tiennent pas ensemble en mémoire : arrêter celui de ce projet (JDK dans outils/)
java_du_projet="^$RACINE/outils/jdk-21/bin/java "
pkill -f "$java_du_projet" || true
for ((i = 0; i < 60; i++)); do pgrep -f "$java_du_projet" > /dev/null || break; sleep 0.5; done

journal="$(mktemp)"
"$sdk/emulator/emulator" -avd "${AVD:-$("$sdk/emulator/emulator" -list-avds | head -1)}" -port "$port" \
  -read-only -no-window -no-audio -no-boot-anim -no-snapshot -memory 3072 > "$journal" 2>&1 &
emulateur=$!
trap 'kill "$emulateur" 2>/dev/null || true; wait "$emulateur" 2>/dev/null || true; rm -f "$journal"' EXIT
for ((i = 0; i < 90; i++)); do
  kill -0 "$emulateur" 2>/dev/null || { tail -20 "$journal" >&2; exit 1; }
  [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break
  sleep 2
done
[ "$i" -lt 90 ] || { echo "L'émulateur ne démarre pas" >&2; tail -20 "$journal" >&2; exit 1; }

sorties="$MOLLY/app/build/outputs/apk"
adb install -r -g "$(ls "$sorties"/prodWebsite/debug/*.apk)"
adb install -r -g "$(ls "$sorties"/androidTest/prodWebsite/debug/*.apk)"
echec=0
for cas in "$seen_by#followsTheLastMessageSeenByEachMember" "$seen_by#showsThePhotoAgainAfterReopening" \
  "$seen_by#showsNothingInDirectConversations" \
  "$tests.tabs.ConversationTabsInstrumentationTest#opensSwitchesAndClosesConversations" \
  "$photos#replacesTheirPhotoOnThisDeviceOnly" "$photos#beforeUpdate" "$photos#afterUpdate"; do
  # Une photo choisie doit survivre à l'installation d'un nouvel APK : données gardées
  if [[ "$cas" = *#afterUpdate ]]; then adb install -r -g "$(ls "$sorties"/prodWebsite/debug/*.apk)"
  else adb shell pm clear "$appli" > /dev/null; fi
  # « am instrument » réussit même si le test échoue
  resultat="$(adb shell am instrument -w -e class "$cas" "$appli.test/org.thoughtcrime.securesms.testing.SignalTestRunner")"
  echo "$resultat"
  if ! grep -q '^OK (1 test)' <<< "$resultat"; then
    echec=1
    adb logcat -d -b crash | tail -60
  fi
done
if [ -n "${1:-}" ]; then
  for image in $(adb shell 'ls /data/local/tmp/seenby-*.png /data/local/tmp/tabs-*.png 2>/dev/null' | tr -d '\r'); do adb pull "$image" "$1/"; done
fi
exit "$echec"
