#!/bin/bash
set -euo pipefail
[[ -f /.dockerenv && -f /recipe/grub.cfg ]] || exit 1
umask 022
export DEBIAN_FRONTEND=noninteractive
# Remove container-only defaults before creating the live filesystem.
rm -f /usr/sbin/policy-rc.d /etc/dpkg/dpkg.cfg.d/{docker*,01_piorko}
rm -f /etc/apt/apt.conf.d/docker-*
apt-get clean
rm -rf /var/lib/apt/lists/*
truncate -s0 /etc/machine-id
rm -f /var/lib/dbus/machine-id /var/lib/systemd/random-seed
ln -s /etc/machine-id /var/lib/dbus/machine-id
passwd -l root
# Preserve the signed Debian sources. This image has no offline APT pool.
sed -i '/^  - sources-media$/d; /^  - sources-media-unmount$/d; /^  - sources-final$/d' /etc/calamares/settings.conf
sed -i '/^Name=Install Debian/a Name[pl]=Zainstaluj Piórko Linux' /usr/share/applications/calamares-install-debian.desktop
bash /recipe/branding.sh
bash /recipe/fixes.sh
bash /recipe/desktop.sh
plymouth-set-default-theme piorko
sed -i 's/^# pl_PL.UTF-8 UTF-8/pl_PL.UTF-8 UTF-8/;s/^# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
ln -sf /etc/locale.alias /usr/share/locale/locale.alias
locale-gen
update-locale LANG=pl_PL.UTF-8
ln -snf /usr/share/zoneinfo/Europe/Warsaw /etc/localtime
sed -i 's/^XKBLAYOUT=.*/XKBLAYOUT="pl"/' /etc/default/keyboard
systemctl enable sddm NetworkManager zramswap live-config piorko-medium.service
systemctl set-default graphical.target
# Debian live-config predates the Plasma 6 session file names.
test -f /usr/share/xsessions/plasmax11.desktop
sed -i 's/^Session=.*/Session=plasmax11.desktop/' /usr/lib/live/config/0085-sddm
grep -qx 'Session=plasmax11.desktop' /usr/lib/live/config/0085-sddm
mkdir -p /image/{boot/grub,live}
cp /recipe/grub.cfg /image/boot/grub/grub.cfg
cp -a /usr/share/grub/themes/piorko /image/boot/grub/
kernels=(/boot/vmlinuz-*-amd64)
(( ${#kernels[@]} == 1 )) || { echo "Oczekiwano jednego jądra: ${kernels[*]}" >&2; exit 1; }
kver=${kernels[0]#/boot/vmlinuz-}
# live-tools turns update-initramfs into a no-op when /proc/cmdline has
# boot=live, which a container sees if the build host itself runs Live.
initramfs=/usr/sbin/update-initramfs.orig.initramfs-tools
[[ -x $initramfs ]] || initramfs=update-initramfs
if [[ -f /boot/initrd.img-$kver ]]; then "$initramfs" -u -k "$kver"; else "$initramfs" -c -k "$kver"; fi
cp "/boot/vmlinuz-$kver" /image/live/vmlinuz
cp "/boot/initrd.img-$kver" /image/live/initrd.img
lsinitramfs /image/live/initrd.img > /tmp/initfiles
grep -x 'scripts/live' /tmp/initfiles
dpkg-query -W -f='${Package} ${Version}\n' > /image/live/filesystem.packages
