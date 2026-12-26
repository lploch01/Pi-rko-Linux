#!/bin/bash
set -euo pipefail
[[ -f /recipe/grub.cfg && ( -e /.dockerenv || -f /recipe/.remaster ) ]] || exit 1
theme=/usr/share/wallpapers/Next/contents
mkdir -p "$theme/images_dark"
for src in "$theme/images/"*.png; do
    test -s "$src"
    ln -sfn "../images/${src##*/}" "$theme/images_dark/${src##*/}"
done

layout=/usr/share/plasma/layout-templates/org.kde.plasma.desktop.defaultPanel/contents/layout.js
sed -i 's/piorkoLauncher = panel.addWidget("org.kde.plasma.kickoff")/piorkoLauncher = panel.addWidget("pl.piorko.menu")/' "$layout"
grep -Fq 'panel.addWidget("pl.piorko.menu")' "$layout"

bash /recipe/login-theme.sh
bash /recipe/wallet.sh
# Reuse the KDE action so that settings list it only once.
source /recipe/divert.sh
piorko_keep --copy /usr/share/kglobalaccel/org.kde.plasma-systemmonitor.desktop
sed -i 's/^X-KDE-Shortcuts=.*/X-KDE-Shortcuts=Alt+Shift+Esc/' /usr/share/kglobalaccel/org.kde.plasma-systemmonitor.desktop
grep -q 'Alt+Shift+Esc' /usr/share/kglobalaccel/org.kde.plasma-systemmonitor.desktop
install -m755 /recipe/live-session.sh /usr/lib/live/config/0991-piorko-session
