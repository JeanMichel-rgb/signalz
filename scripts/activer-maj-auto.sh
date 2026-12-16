#!/usr/bin/env bash
# Vérifie chaque jour s'il y a une nouvelle version (minuterie systemd de l'utilisateur).
# activer-maj-auto.sh --desactiver pour arrêter.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
unites="$HOME/.config/systemd/user"
if [ "${1:-}" = "--desactiver" ]; then
  systemctl --user disable --now signal-vu-par-maj.timer
  rm -f "$unites"/signal-vu-par-maj.{service,timer}
  systemctl --user daemon-reload
  echo "Mises à jour automatiques désactivées."
  exit 0
fi
mkdir -p "$unites"
cat > "$unites/signal-vu-par-maj.service" <<FIN
[Unit]
Description=Met à jour Signal vu par

[Service]
Type=oneshot
ExecStart="$RACINE/scripts/mettre-a-jour.sh"
Nice=15
IOSchedulingClass=idle
TimeoutStartSec=1h
FIN
cat > "$unites/signal-vu-par-maj.timer" <<'FIN'
[Unit]
Description=Cherche chaque jour une nouvelle version de Signal vu par

[Timer]
OnCalendar=daily
RandomizedDelaySec=30min
Persistent=true

[Install]
WantedBy=timers.target
FIN
systemctl --user daemon-reload
systemctl --user enable --now signal-vu-par-maj.timer
systemctl --user list-timers signal-vu-par-maj.timer --no-pager
