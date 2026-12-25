#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if (( EUID == 0 )) || ! grep -Eq 'Piórko Linux 0\.1\.[34]' /etc/os-release || grep -qw boot=live /proc/cmdline; then
    echo 'Uruchom w Konsoli zainstalowanego Piórka 0.1.3 lub 0.1.4 bez sudo.' >&2
    exit 1
fi
cfg=${XDG_CONFIG_HOME:-$HOME/.config}/plasma-org.kde.plasma.desktop-appletsrc
widgets=${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids
src=profile/includes.chroot/usr
if ! grep -qx 'plugin=pl.piorko.menu' "$cfg"; then
    echo 'Najpierw dodaj Menu Piórka do panelu.' >&2
    exit 1
fi
systemctl --user is-active --quiet plasma-plasmashell.service
sudo -v
backup=$(mktemp -d "$HOME/piorko-kopia-XXXXXXXX")
echo "Kopia w $backup"
cp "$cfg" "$backup/"
if [[ -d "$widgets/pl.piorko.menu" ]]; then cp -r "$widgets/pl.piorko.menu" "$backup/"; fi
cp /usr/local/bin/piorko-jasnosc "$backup/"
sudo cp -p /etc/pam.d/sddm "$backup/sddm"
if [[ -f /etc/xdg/kwalletrc ]]; then sudo cp -p /etc/xdg/kwalletrc "$backup/"; fi
sudo bash wallet.sh
sudo install -m755 "$src/local/bin/piorko-jasnosc" /usr/local/bin/
mkdir -p "$widgets"
cp -r "$src/share/plasma/plasmoids/pl.piorko.menu" "$widgets/"
systemctl --user restart plasma-plasmashell.service
echo 'Gotowe. Uruchom komputer ponownie, żeby zakończyć bieżącą sesję KWallet.'
