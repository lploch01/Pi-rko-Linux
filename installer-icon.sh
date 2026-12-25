#!/bin/sh
set -eu
grep -qw 'boot=live' /proc/cmdline || exit 0
xdg-user-dirs-update
desktop=$(xdg-user-dir DESKTOP)
case "$desktop" in "$HOME"/*) ;; *) exit 1 ;; esac
install -Dm755 /usr/share/applications/calamares-install-debian.desktop \
    "$desktop/calamares-install-debian.desktop"
