#!/bin/bash
set -euo pipefail
[[ -f /.dockerenv && -f /recipe/grub.cfg ]] || exit 1
umask 022
root=${1:-}
[[ -z $root || $root == /system ]] || exit 1

source /recipe/divert.sh
cd /recipe/profile/includes.chroot
# Piórko's PNGs replace KDE's "Next" wallpaper; KDE's stay in /usr/share/piorko/debian.
for src in "$root"/usr/share/wallpapers/Next/contents/images{,_dark}/*.png "$root/usr/share/wallpapers/Next/metadata.json"; do
    piorko_keep "${src#"$root"}"
done
while IFS= read -r -d '' file; do
    mode=0644
    case "$file" in ./usr/local/bin/*|./usr/lib/systemd/system-sleep/piorko-debug|./usr/lib/systemd/user-generators/60-piorko-gpu|./usr/lib/systemd/system-shutdown/*|./usr/lib/piorko/calamares-*|./etc/grub.d/*) mode=0755 ;; esac
    install -D -m "$mode" "$file" "$root/$file"
done < <(find . -type f -print0)

# Keep Debian identifiers for APT. The system icon is available by name or path.
# base-files updates write Debian's os-release next to Piórko's.
piorko_keep /usr/lib/os-release
sed -e '/^LOGO=/d' -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Piórko Linux 0.1.6 (Debian 13)"/' \
    "$root/usr/share/piorko/debian/usr/lib/os-release" > /tmp/piorko-release
echo LOGO=piorko >> /tmp/piorko-release
install -m 0644 /tmp/piorko-release "$root/usr/lib/os-release"
ln -sfn ../usr/lib/os-release "$root/etc/os-release"
icon=/usr/share/pixmaps/piorko.png
install -Dm644 "$root$icon" "$root/usr/share/icons/hicolor/512x512/apps/piorko.png"

# Keep Debian's installer modules and bootloader identifier.
cd "$root/etc/calamares/branding"
cp -aT debian piorko
cd piorko
ln -sfn "$icon" piorko.png
sed -i -E '
  s/^componentName:.*/componentName: piorko/
  s/^    (productName|shortProductName):.*/    \1: Piórko Linux/
  s/^    (version|shortVersion):.*/    \1: "0.1.6"/
  s/^    (versionedName|shortVersionedName):.*/    \1: Piórko Linux 0.1.6/
  s/^    (productLogo|productIcon|productWelcome):.*/    \1: "piorko.png"/
' branding.desc
sed -i 's/slide1.png/piorko.png/g;s/Welcome to Debian GNU\/Linux./Witamy w Piórko Linux./;s/The rest of the installation is automated and should complete in a few minutes./Instalacja trwa. Zaczekaj na jej zakończenie.<br\/><br\/>Po instalacji uruchom komputer ponownie. Gdy pojawi się prośba,<br\/>wyjmij nośnik instalacyjny i naciśnij Enter./' show.qml
grep -Fq 'wyjmij nośnik instalacyjny i naciśnij Enter.' show.qml
sed -i 's/^branding:.*/branding: piorko/' ../../settings.conf
sed -i 's/^Icon=.*/Icon=piorko/;s/^Name=Install Debian$/Name=Install Piórko Linux/' \
  "$root/usr/share/applications/calamares-install-debian.desktop"

# Set the icon when KDE creates a new default panel. Existing panels stay intact.
layout="$root/usr/share/plasma/layout-templates/org.kde.plasma.desktop.defaultPanel/contents/layout.js"
piorko_keep --copy "${layout#"$root"}"
if ! grep -Fq 'piorkoLauncher.writeConfig' "$layout"; then
    sed -i '/^panel.addWidget("org.kde.plasma.kickoff")$/c\
var piorkoLauncher = panel.addWidget("org.kde.plasma.kickoff")\
piorkoLauncher.currentConfigGroup = ["General"]\
piorkoLauncher.writeConfig("icon", "piorko")' "$layout"
fi
grep -Fq 'piorkoLauncher.writeConfig("icon", "piorko")' "$layout"
install -m 0644 "$root$icon" "$root/usr/share/plymouth/themes/piorko/piorko.png"
