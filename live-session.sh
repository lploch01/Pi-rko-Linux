#!/bin/sh
set -eu
grep -qw 'boot=live' /proc/cmdline || exit 0
# This overlay disappears when Live shuts down. Never change /etc/skel.
cat >/etc/xdg/kscreenlockerrc <<'EOF'
[Daemon]
Autolock=false
LockOnResume=false
EOF
for profile in AC Battery LowBattery; do
    printf '[%s][SuspendAndShutdown]\nAutoSuspendAction=0\n' "$profile"
done >/etc/xdg/powerdevilrc
