#!/usr/bin/env bash
# Vérifie chaque jour s'il y a une nouvelle version (minuterie systemd de l'utilisateur).
# activer-maj-auto.sh --desactiver pour arrêter.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
unites="$HOME/.config/systemd/user"
if [ "${1:-}" = "--desactiver" ]; then
  systemctl --user disable --now signal-vu-par-maj.timer signal-vu-par-maj-android.timer
  rm -f "$unites"/signal-vu-par-maj{,-android}.{service,timer}
  systemctl --user daemon-reload
  echo "Mises à jour automatiques désactivées."
  exit 0
fi
mkdir -p "$unites"
cat > "$unites/signal-vu-par-maj.service" <<FIN
[Unit]
Description=Met à jour Signalz

[Service]
Type=oneshot
ExecStart="$RACINE/scripts/mettre-a-jour.sh"
Nice=15
IOSchedulingClass=idle
TimeoutStartSec=1h
FIN
cat > "$unites/signal-vu-par-maj.timer" <<'FIN'
[Unit]
Description=Cherche chaque jour une nouvelle version de Signalz

[Timer]
OnCalendar=daily
RandomizedDelaySec=30min
Persistent=true

[Install]
WantedBy=timers.target
FIN
# Android : après le PC, jamais en même temps (mémoire)
cat > "$unites/signal-vu-par-maj-android.service" <<FIN
[Unit]
Description=Publie Signalz pour Android quand Molly change
After=signal-vu-par-maj.service

[Service]
Type=oneshot
ExecStart="$RACINE/scripts/mettre-a-jour-android.sh"
Nice=15
IOSchedulingClass=idle
TimeoutStartSec=3h
FIN
sed 's/nouvelle version de Signalz/nouvelle version de Molly/' "$unites/signal-vu-par-maj.timer" \
  > "$unites/signal-vu-par-maj-android.timer"
systemctl --user daemon-reload
systemctl --user enable --now signal-vu-par-maj.timer signal-vu-par-maj-android.timer
systemctl --user list-timers 'signal-vu-par-maj*' --no-pager
