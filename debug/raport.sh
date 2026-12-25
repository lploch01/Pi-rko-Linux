#!/usr/bin/env bash
# Uruchamiaj jako użytkownik sesji KDE, żeby zachować dostęp do jego dziennika.
set -u
umask 077
export SYSTEMD_COLORS=0 SYSTEMD_PAGER=cat
log=$(mktemp "$HOME/piorko-raport-XXXXXXXX.txt") || exit 1
system=()
if (( EUID != 0 )) && sudo -n true 2>/dev/null; then system=(sudo -n); fi
section() {
    printf '\n--- %s ---\n' "$*"
    timeout 15 "$@" || printf 'Kod wyjścia %s\n' "$?"
}
{
    date -Is
    grep '^PRETTY_NAME=' /etc/os-release
    printf 'Sesja %s\n' "${XDG_SESSION_TYPE:-nieznana}"
    section uname -rm
    section free -h
    section /usr/sbin/zramctl
    section systemctl --failed --no-pager
    section systemctl --user --failed --no-pager
    section systemd-analyze time
    section systemd-analyze critical-chain
    section "${system[@]}" journalctl -b -p warning -n 150 --no-hostname --no-pager
    section "${system[@]}" journalctl -b -u sddm -u live-config -n 80 --no-hostname --no-pager
    section "${system[@]}" journalctl -b -k -p warning -n 80 --no-hostname --no-pager
    if (( EUID != 0 )) && sudo -n true 2>/dev/null; then
        section sudo -n journalctl -b "_UID=$UID" -p warning -n 100 --no-hostname --no-pager
    else
        section journalctl --user -b -p warning -n 100 --no-hostname --no-pager
    fi
    section lsblk -o NAME,TYPE,SIZE,RO
    section ls -l /var/cache/cracklib
    section xdg-user-dir DESKTOP
} >"$log" 2>&1
printf 'Raport zapisano w %s\nPrzejrzyj go przed udostępnieniem. W trybie Live skopiuj plik przed restartem.\n' "$log"
