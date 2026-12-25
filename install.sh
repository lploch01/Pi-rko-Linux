#!/bin/bash
set -euo pipefail
[[ -f /.dockerenv && -f /recipe/grub.cfg ]] || exit 1
umask 022
export DEBIAN_FRONTEND=noninteractive
export LC_ALL=C
sed -i 's/^Components: main$/Components: main non-free-firmware/' /etc/apt/sources.list.d/debian.sources
apt-get -o Acquire::Retries=3 update
# Keep Polish and English translations for the initial image.
rm -f /etc/dpkg/dpkg.cfg.d/docker /etc/apt/apt.conf.d/docker-*
echo 'path-exclude=/usr/share/locale/*' > /etc/dpkg/dpkg.cfg.d/01_piorko
echo 'path-include=/usr/share/locale/pl*' >> /etc/dpkg/dpkg.cfg.d/01_piorko
echo 'path-include=/usr/share/locale/en*' >> /etc/dpkg/dpkg.cfg.d/01_piorko
apt-get -o Acquire::Retries=3 install -y --no-install-recommends $(cat /recipe/profile/package-lists/*.list.chroot)
mkdir -p /usr/share/piorko/grub
cd /usr/share/piorko/grub
apt-get download grub-pc grub-efi-amd64
apt-get clean
