#!/bin/bash
# Writes the hybrid Live ISO (DVD and USB stick) from an image tree.
# BIOS starts GRUB from grub-pc-bin. UEFI starts Debian's signed shim and
# GRUB, so the medium also boots with Secure Boot enabled.
# Usage: iso.sh IMAGE_DIR OUTPUT.iso VOLUME_ID
set -euo pipefail
image=$1 out=$2 volid=$3
signed=/usr/lib/grub/x86_64-efi-signed/gcdx64.efi.signed
shim=/usr/lib/shim
for f in "$signed" "$shim/shimx64.efi.signed" "$shim/mmx64.efi.signed" \
         /usr/lib/grub/i386-pc/boot_hybrid.img "$image/boot/grub/grub.cfg"; do
    test -s "$f"
done
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Only this build carries the marker, so GRUB finds its own medium even when
# another Debian-based stick is plugged in.
mark=/.disk/piorko-$(cat /proc/sys/kernel/random/uuid)
rm -rf "$image/.disk" "$image/EFI" "$image/boot/grub/i386-pc" "$image/boot/grub/fonts" \
    "$image/boot/grub/efi.img"
mkdir -p "$image/.disk" "$image/EFI/BOOT" "$image/boot/grub/i386-pc" "$image/boot/grub/fonts"
: >"$image$mark"
# Without a boot path from the firmware, the signed GRUB looks for this file
# and reads /boot/grub/grub.cfg from that medium.
echo "Piórko Linux Live amd64 ($volid)" >"$image/.disk/info"
cp /usr/share/grub/unicode.pf2 "$image/boot/grub/fonts/"
cat >"$work/find.cfg" <<EOF
search --no-floppy --set=root --file $mark
set prefix=(\$root)/boot/grub
EOF

# BIOS: El Torito core image; the hybrid MBR starts the same core from a stick.
cp /usr/lib/grub/i386-pc/*.mod /usr/lib/grub/i386-pc/*.lst "$image/boot/grub/i386-pc/"
grub-mkimage -O i386-pc-eltorito -d /usr/lib/grub/i386-pc -p /boot/grub \
    -c "$work/find.cfg" -o "$image/boot/grub/i386-pc/eltorito.img" \
    biosdisk iso9660 part_msdos part_gpt search search_fs_file

# UEFI: shim starts grubx64.efi from its own directory. The signed GRUB reads
# grub.cfg next to it, which hands over to /boot/grub/grub.cfg on the medium.
# The same files sit in the ISO tree for sticks written as a FAT copy.
cp "$shim/shimx64.efi.signed" "$image/EFI/BOOT/BOOTX64.EFI"
cp "$shim/mmx64.efi.signed" "$image/EFI/BOOT/mmx64.efi"
cp "$signed" "$image/EFI/BOOT/grubx64.efi"
{ cat "$work/find.cfg"; echo 'configfile $prefix/grub.cfg'; } >"$image/EFI/BOOT/grub.cfg"
kib=$(du -sk "$image/EFI" | cut -f1)
mkfs.vfat -C -n PIORKO_EFI "$image/boot/grub/efi.img" $((kib + 1024)) >/dev/null
mmd -i "$image/boot/grub/efi.img" ::/EFI ::/EFI/BOOT
mcopy -i "$image/boot/grub/efi.img" "$image"/EFI/BOOT/* ::/EFI/BOOT/

xorriso -as mkisofs -r -V "$volid" -o "$out" \
    -b boot/grub/i386-pc/eltorito.img -no-emul-boot -boot-load-size 4 -boot-info-table \
    --grub2-boot-info --grub2-mbr /usr/lib/grub/i386-pc/boot_hybrid.img \
    --efi-boot boot/grub/efi.img -efi-boot-part --efi-boot-image \
    --protective-msdos-label \
    --sort-weight 0 / --sort-weight 1 /boot "$image"
