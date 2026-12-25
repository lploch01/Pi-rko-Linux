#!/bin/bash
set -euo pipefail
[[ -f /.dockerenv && -f /recipe/grub.cfg ]] || exit 1
umask 022
cd /
# Don't embed container mounts, identifiers, logs or the build tree.
mksquashfs / /image/live/filesystem.squashfs -noappend -no-progress \
  -comp zstd -Xcompression-level 12 -b 1M -processors 2 -mem 512M \
  -wildcards -e 'proc/*' 'sys/*' 'dev/*' 'tmp/*' 'run/*' 'var/log/*' \
  'var/tmp/*' 'root/*' .dockerenv recipe image etc/hostname etc/hosts etc/resolv.conf
unsquashfs -s /image/live/filesystem.squashfs
