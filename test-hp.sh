#!/bin/bash
set -euo pipefail
export LC_ALL=C
umask 077
cd "$(dirname "$0")"
case ${1:-} in wayland|x11) mode=$1 ;; *) exit 2 ;; esac
check() {
    sid=$(loginctl show-seat seat0 -p ActiveSession --value)
    [[ -n $sid && $(loginctl show-session "$sid" -p Type --value) == "$mode" && $(loginctl show-session "$sid" -p Name --value) == "$USER" ]] || { echo "Zaloguj sie na HP do $mode"; exit 1; }
    grep -q '\[deep\]' /sys/power/mem_sleep
    [[ -z $(cat /sys/class/rtc/rtc0/wakealarm) && $(cat /sys/class/power_supply/ACAD/online) == 1 ]]
    [[ $(cat /sys/fs/ext4/sda2/errors_count) == 0 ]]
}
check
sudo -v
if [[ $mode == wayland ]]; then sudo bash instaluj-debug.sh; fi
sudo smartctl -q noserial -a /dev/sda > "$mode-smart" || echo 'Sprawdz SMART'
sudo journalctl -k -b --no-pager -g 'ata1:|ata1.00: (exception|failed command)|I/O error|EXT4-fs error|ahci .*AHCI vers' > "$mode-ata"
if grep -E 'failed command|I/O error|EXT4-fs error|hard resetting' "$mode-ata"; then echo 'Sprawdz SATA'; exit 1; fi
echo "Gotowy do testu $mode - deep. Zapisz prace, pozostaw otwarta pokrywe i zasilacz."
echo "Nacisnij Enter aby uspic na ok. 30 sekund lub wpisz n, aby pominac."
read -r ok
[[ -z $ok ]] || exit 0
check
sudo -v
sudo systemd-run --collect --unit="piorko-test-$mode" /bin/bash -ec '
   test -z "$(cat /sys/class/rtc/rtc0/wakealarm)"
   grep -q "\[deep\]" /sys/power/mem_sleep
   start=$(cat /sys/power/suspend_stats/success)
   sync
   /usr/sbin/rtcwake -m no -s 35
   trap "echo 0 >/sys/class/rtc/rtc0/wakealarm" EXIT
   systemctl suspend
   for i in {1..25}; do
       sleep 1
       if (( $(cat /sys/power/suspend_stats/success) > start )); then exit 0; fi
   done
   exit 1'
echo "Test zlecony. Po wybudzeniu sprawdz obraz na ekranie HP."
