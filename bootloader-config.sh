#!/bin/bash
# Called by Calamares after unpackfs and before the bootloader module.
set -euo pipefail
mapfile -t roots < <(findmnt -rn -t proc -o TARGET | sed -n 's|^\(/tmp/calamares-root-[[:alnum:]_]*\)/proc$|\1|p')
(( ${#roots[@]} == 1 )) || { echo "Expected one Calamares target" >&2; exit 1; }
root=${roots[0]}
mountpoint -q "$root"
if [[ $(findmnt -n -o SOURCE --mountpoint "$root") == /dev/mapper/luks* ]]; then
    echo UMASK=0077 > "$root/etc/initramfs-tools/conf.d/initramfs-permissions"
fi
pkg=grub-pc
[[ ! -d /sys/firmware/efi ]] || pkg=grub-efi-amd64
export DEBIAN_FRONTEND=noninteractive
chroot "$root" dpkg -i "/usr/share/piorko/grub/$pkg.deb"
mkdir -p "$root/boot/grub"
test -f "$root/etc/default/grub"
chroot "$root" update-grub
