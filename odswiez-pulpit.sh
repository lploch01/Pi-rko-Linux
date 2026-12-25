#!/bin/bash
# Apply only the desktop additions to an installed Piórko 0.1.3.
set -euo pipefail
cd "$(dirname "$0")"
if (( EUID == 0 )) || ! grep -Fq 'Piórko Linux 0.1.3' /etc/os-release || grep -qw boot=live /proc/cmdline; then
    echo 'Uruchom jako użytkownik zainstalowanego Piórka 0.1.3 w Konsoli KDE.' >&2
    exit 1
fi
cfg=${XDG_CONFIG_HOME:-$HOME/.config}
data=${XDG_DATA_HOME:-$HOME/.local/share}
src=profile/includes.chroot
systemctl --user is-active --quiet plasma-plasmashell.service
backup=$(mktemp -d "$HOME/piorko-kopia-XXXXXXXX")
echo "Kopia w $backup"
for f in plasma-org.kde.plasma.desktop-appletsrc kglobalshortcutsrc; do
    if [[ -f $cfg/$f ]]; then cp "$cfg/$f" "$backup"; fi
done
sudo -v
sudo install -Dm644 "$src/usr/share/wallpapers/Next/contents/images/2688x1512.png" /usr/share/wallpapers/Next/contents/images/2688x1512.png
sudo bash login-theme.sh
sudo install -Dm644 "$src/etc/sddm.conf.d/90-piorko.conf" /etc/sddm.conf.d/90-piorko.conf
sudo install -m755 "$src"/usr/local/bin/piorko-{jasnosc,klawisze} /usr/local/bin/
mkdir -p "$data"/{plasma/plasmoids,wallpapers,applications}
cp -r "$src/usr/share/plasma/plasmoids/pl.piorko.menu" "$data/plasma/plasmoids/"
cp -r "$src"/usr/share/wallpapers/{Next,Piorko-*} "$data/wallpapers/"
cp "$src"/usr/share/applications/piorko-{Down,Up}.desktop "$data/applications/"
kwriteconfig6 --file kglobalshortcutsrc --group services --group org.kde.plasma-systemmonitor.desktop --key _launch 'Alt+Shift+Esc'
plasma-apply-wallpaperimage "$data/wallpapers/Next/"
trap 'systemctl --user start plasma-plasmashell.service' EXIT
systemctl --user stop plasma-plasmashell.service
sed -i 's/^plugin=org.kde.plasma.kickoff$/plugin=pl.piorko.menu/' "$cfg/plasma-org.kde.plasma.desktop-appletsrc"
systemctl --user start plasma-plasmashell.service
trap - EXIT
echo 'Gotowe. Wyloguj się i zaloguj ponownie, żeby wczytać skróty. Motyw SDDM zobaczysz po restarcie.'
