#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
version=$(<VERSION)
name=piorko-$version-amd64
(cd out && sha256sum --check "$name.iso.sha256")
awk '
    NR==FNR { installed[$1]=1; next }
    NF!=1 || !($1 in installed) { print "Brak pakietu lub niepoprawny wpis:", $0; error=1 }
    END { exit error }
' "out/$name.packages" profile/package-lists/*.list.chroot
if command -v xorriso >/dev/null; then
    report=$(xorriso -indev "out/$name.iso" -report_el_torito plain 2>&1)
    grep -E "El Torito boot img .*BIOS +y" <<< "$report"
    grep -E "El Torito boot img .*UEFI +y" <<< "$report"
    for path in /boot/grub/grub.cfg /boot/grub/piorko/theme.txt /boot/grub/piorko/piorko.png /live/vmlinuz /live/initrd.img /live/filesystem.squashfs; do
        xorriso -indev "out/$name.iso" -ls "$path" 2>&1 | grep -F "${path##*/}"
    done
fi
echo 'Suma SHA-256 i lista pakietów są zgodne.'
if command -v xorriso >/dev/null && command -v unsquashfs >/dev/null; then
    iso="out/$name.iso"
    lba=$(xorriso -indev "$iso" -find /live/filesystem.squashfs -exec report_lba -- 2>/dev/null |
        awk -F, '/File data lba:/ {print $2+0}')
    [[ $lba =~ ^[0-9]+$ ]]
    read_image_file() {
        unsquashfs -processors 1 -offset "$((lba * 2048))" -cat "$iso" "$1"
    }
    for path in etc/xdg/fastfetch/config.jsonc usr/share/piorko/piorko.txt \
        usr/share/pixmaps/piorko.png usr/share/applications/piorko-fastfetch.desktop \
        etc/xdg/kcm-about-distrorc usr/share/grub/themes/piorko/theme.txt usr/share/grub/themes/piorko/piorko.png \
        usr/share/plymouth/themes/piorko/piorko.plymouth usr/share/plymouth/themes/piorko/piorko.script \
        etc/calamares/modules/netinstall.conf usr/lib/calamares/modules/piorko-apt-{prep,done}/module.desc \
        usr/lib/piorko/calamares-apt usr/lib/systemd/system-shutdown/piorko-medium.shutdown \
        usr/share/applications/piorko-aktualizacje.desktop usr/lib/systemd/system/piorko-medium.service \
        etc/live/tools.conf; do
        read_image_file "$path" | cmp - "profile/includes.chroot/$path"
    done
    for path in usr/share/wallpapers/{Next,Piorko-Siatka,Piorko-Swit,Piorko-Noc}/{metadata.json,contents/images/{1366x768,1600x900,1920x1080,1920x1200,2560x1440,2688x1512}.png} \
        usr/share/plasma/plasmoids/pl.piorko.menu/{metadata.json,contents/ui/main.qml,contents/ui/Tiles.js,contents/config/main.xml} \
        usr/lib/systemd/user-generators/60-piorko-gpu usr/lib/systemd/system-sleep/piorko-debug \
        etc/sddm.conf.d/90-piorko.conf usr/local/bin/piorko-jasnosc usr/local/bin/piorko-grafika; do
        read_image_file "$path" | cmp - "profile/includes.chroot/$path"
    done
    # systemd silently skips a generator or sleep hook without the execute bit.
    # hwclock (util-linux-extra) is needed by the Calamares hwclock step.
    for path in usr/lib/systemd/user-generators/60-piorko-gpu usr/lib/systemd/system-sleep/piorko-debug \
        usr/local/bin/piorko-{debug,grafika,info,jasnosc,klawisze,raport} usr/sbin/hwclock \
        usr/lib/piorko/calamares-apt usr/lib/systemd/system-shutdown/piorko-medium.shutdown; do
        unsquashfs -processors 1 -offset "$((lba * 2048))" -lln "$iso" "$path" |
            grep -E "^-rwxr-xr-x 0/0 .*/$path\$"
    done
    read_image_file usr/lib/live/config/0991-piorko-session | cmp - live-session.sh
    read_image_file usr/share/sddm/themes/piorko/theme.conf | grep -F '2688x1512.png'
    read_image_file usr/share/kglobalaccel/org.kde.plasma-systemmonitor.desktop | grep -F 'Alt+Shift+Esc'
    read_image_file etc/os-release | grep -Fx LOGO=piorko
    read_image_file etc/os-release | grep -F "Piórko Linux $version"
    read_image_file usr/share/calamares/helpers/calamares-bootloader-config | cmp - bootloader-config.sh
    read_image_file etc/calamares/modules/packages.conf | grep -Fx "      - live-boot-initramfs-tools"
    for pkg in grub-pc grub-efi-amd64; do
        read_image_file "usr/share/piorko/grub/$pkg.deb" | wc -c | grep -E '^[1-9][0-9]+$'
    done
    read_image_file usr/bin/add-calamares-desktop-icon | cmp - installer-icon.sh
    read_image_file usr/local/bin/piorko-raport | cmp - debug/raport.sh
    read_image_file etc/calamares/modules/locale.conf | grep -Fx 'zone: "Warsaw"'
    read_image_file etc/calamares/modules/bootloader.conf | grep -Fx 'efiBootloaderId: "piorko"'
    read_image_file etc/calamares/settings.conf | tr '\n' ' ' |
        grep -F -- '- keyboard   - netinstall   - partition' | grep -F -- '- piorko-apt-prep   - packages   - piorko-apt-done'
    read_image_file etc/calamares/modules/welcome.conf | grep -Fx '        - internet'
    unsquashfs -processors 1 -offset "$((lba * 2048))" -lln "$iso" etc/systemd/system/final.target.wants/piorko-medium.service |
        grep -F -- '-> /usr/lib/systemd/system/piorko-medium.service'
    read_image_file etc/calamares/branding/piorko/show.qml | grep -F 'wyjmij nośnik instalacyjny i naciśnij Enter.'
    read_image_file etc/xdg/kwalletrc | grep -Fx 'Enabled[$i]=false'
    read_image_file var/cache/cracklib/cracklib_dict.pwd | wc -c | grep -E '^[1-9][0-9]+$'
    read_image_file etc/pam.d/sddm | grep '^# piorko-wallet .*pam_kwallet5.so auto_start'
    read_image_file etc/calamares/settings.conf | grep -Fx 'branding: piorko'
    read_image_file etc/calamares/branding/piorko/branding.desc | grep -F 'productLogo: "piorko.png"'
    read_image_file usr/share/plasma/layout-templates/org.kde.plasma.desktop.defaultPanel/contents/layout.js |
        grep -F 'piorkoLauncher.writeConfig("icon", "piorko")'
    read_image_file etc/plymouth/plymouthd.conf | grep -Fx Theme=piorko
    read_image_file usr/share/plymouth/themes/piorko/piorko.png |
        cmp - profile/includes.chroot/usr/share/pixmaps/piorko.png
    temp=$(mktemp -d)
    trap 'rm -f "$temp/theme.txt" "$temp/piorko.png" && rmdir "$temp"' EXIT
    for asset in theme.txt piorko.png; do
        xorriso -indev "$iso" -osirrox on -extract "/boot/grub/piorko/$asset" "$temp/$asset" 2>/dev/null
        cmp "$temp/$asset" "profile/includes.chroot/usr/share/grub/themes/piorko/$asset"
    done
    echo 'Oba logo i konfiguracje w obrazie ISO są zgodne z projektem.'
fi
