#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
base=${XDG_DATA_HOME:-$HOME/.local/share}/plasma/plasmoids
widget=pl.piorko.menu
cfg=${XDG_CONFIG_HOME:-$HOME/.config}/plasma-org.kde.plasma.desktop-appletsrc
# ZIP z menu ma widżet obok skryptu, a projekt w profilu.
src=
for dir in "$widget" "../profile/includes.chroot/usr/share/plasma/plasmoids/$widget"; do
    if [[ -f $dir/metadata.json ]]; then src=$dir; break; fi
done
[[ -n $src ]] || { echo "Brak katalogu $widget obok skryptu ani w profilu." >&2; exit 1; }
grep -qx 'plugin=pl.piorko.menu' "$cfg"
systemctl --user is-active --quiet plasma-plasmashell.service
backup=$(mktemp -d "$HOME/piorko-kopia-menu-XXXXXXXX")
echo "Kopia w $backup"
cp "$cfg" "$backup/"
mkdir -p "$base"
if [[ -d "$base/$widget" ]]; then cp -r "$base/$widget" "$backup/"; fi
rm -rf "${base:?}/$widget"
cp -r "$src" "$base/$widget"
systemctl --user restart plasma-plasmashell.service
sleep 3
systemctl --user is-active plasma-plasmashell.service
