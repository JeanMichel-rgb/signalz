#!/usr/bin/env bash
# Ajoute « Signal vu par » au menu des applications, avec son icône noir et blanc.
set -euo pipefail
source "$(dirname "$0")/commun.sh"
donnees="${XDG_DATA_HOME:-$HOME/.local/share}"
icone="$donnees/icons/signal-vu-par-blanc.png"
mkdir -p "$donnees/applications" "$donnees/icons"
cp "$VERSIONS/actuelle/images/signal-logo-desktop-linux.png" "$icone"
# Le nom du fichier doit rester celui de « desktopName » (construire.sh) : GNOME relie
# ainsi la fenêtre à son icône
cat > "$donnees/applications/signal-vu-par.desktop" <<FIN
[Desktop Entry]
Type=Application
Name=Signal vu par
Comment=Signal avec les photos « vu par » dans les groupes
Exec="$RACINE/scripts/lancer.sh"
Icon=$icone
StartupWMClass=signal-vu-par
Terminal=false
Categories=Network;InstantMessaging;Chat;
FIN
desktop-file-validate "$donnees/applications/signal-vu-par.desktop" || true
echo "Ajouté au menu des applications."
