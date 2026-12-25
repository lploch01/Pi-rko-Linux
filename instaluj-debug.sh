#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $EUID == 0 && -f /etc/debian_version && -d /run/systemd/system ]] || exit 1
backup=$(mktemp -d /var/backups/piorko-debug-XXXXXXXX)
echo "Backup: $backup"
for f in usr/local/bin/piorko-debug usr/lib/systemd/system-sleep/piorko-debug etc/systemd/journald.conf.d/70-piorko-debug.conf; do
    if [[ -f /$f ]]; then cp --parents "/$f" "$backup/"; fi
    if [[ $f == *.conf ]]; then mode=644; else mode=755; bash -n "profile/includes.chroot/$f"; fi
    install -D -m "$mode" "profile/includes.chroot/$f" "/$f"
done
mkdir -p /var/log/journal
systemd-tmpfiles --create --prefix /var/log/journal
systemctl restart systemd-journald
journalctl --flush
/usr/lib/systemd/system-sleep/piorko-debug check install
journalctl --sync
journalctl --directory=/var/log/journal -t piorko-debug -n 1 --no-pager | grep -F 'check install'
journalctl --disk-usage
echo 'Piorko Debug OK'
