#!/bin/bash
# Source checks without root, network or hardware. Run: bash tests/run.sh
set -uo pipefail
cd "$(dirname "$0")/.."
fails=0 skips=0
ok()   { printf 'OK    %s\n' "$1"; }
bad()  { printf 'BŁĄD  %s\n' "$1"; fails=$((fails + 1)); }
skip() { printf 'POMIŃ %s\n' "$1"; skips=$((skips + 1)); }
py=
for c in python3 python; do  # Windows may expose a non-working Store alias.
    if command -v "$c" >/dev/null && "$c" -c pass 2>/dev/null; then py=$c; break; fi
done
inc=profile/includes.chroot
version=$(<VERSION)

# Shell syntax.
for f in *.sh debug/*.sh tests/*.sh $inc/usr/local/bin/piorko-{debug,grafika,klawisze} \
         $inc/usr/lib/systemd/system-sleep/piorko-debug $inc/usr/lib/piorko/calamares-{apt,boot}; do
    bash -n "$f" 2>/dev/null && ok "bash -n $f" || bad "bash -n $f"
done
for f in live-session.sh installer-icon.sh $inc/usr/local/bin/piorko-info \
         $inc/usr/lib/systemd/user-generators/60-piorko-gpu $inc/usr/lib/systemd/system-shutdown/piorko-medium.shutdown \
         $inc/etc/grub.d/10_piorko; do
    sh -n "$f" 2>/dev/null && ok "sh -n $f" || bad "sh -n $f"
done

# Line endings: Linux files LF, the Windows batch file CRLF.
# Count bytes with tr: grep on Windows (MSYS) hides CR in text mode.
crfiles=$(find . \( -path ./build -o -path ./out -o -path ./.git \) -prune -o -type f \
    ! -name '*.cmd' ! -name '*.png' ! -name '*.iso' ! -name '*.zip' ! -name '*.tar' -print |
    while IFS= read -r f; do [[ $(tr -cd '\r' <"$f" | wc -c) == 0 ]] || printf '%s ' "$f"; done)
[[ -z $crfiles ]] && ok "końce linii LF" || bad "CRLF w plikach Linuksa: $crfiles"
lines=$(wc -l <Start-Piorko.cmd); crlf=$(tr -cd '\r' <Start-Piorko.cmd | wc -c)
(( lines == crlf )) && ok "Start-Piorko.cmd ma CRLF" || bad "Start-Piorko.cmd: $crlf CR na $lines wierszy"

# Python syntax and JSON.
if [[ -n $py ]]; then
    for f in *.py debug/*.py $inc/usr/local/bin/piorko-jasnosc; do
        "$py" -c 'import ast,sys; ast.parse(open(sys.argv[1], encoding="utf-8").read())' "$f" \
            && ok "python $f" || bad "python $f"
    done
    while IFS= read -r -d '' f; do
        "$py" -c 'import json,sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$f" \
            && ok "json $f" || bad "json $f"
    done < <(find $inc -name '*.json' -print0)
else skip "python"; fi

# Package lists: one name per line, no duplicates.
lists=(profile/package-lists/*.list.chroot)
if awk 'NF!=1 || $1 !~ /^[a-z0-9][a-z0-9+.-]+$/ { print FILENAME": "FNR": "$0; e=1 } END { exit e }' "${lists[@]}"; then
    ok "format list pakietów"; else bad "format list pakietów"; fi
dups=$(cat "${lists[@]}" | sort | uniq -d)
[[ -z $dups ]] && ok "brak powtórzeń pakietów" || bad "powtórzone pakiety: $dups"
for p in plasma-discover packagekit kde-config-updates mesa-va-drivers util-linux-extra shim-signed grub-efi-amd64-signed; do
    grep -qx "$p" "${lists[@]}" && ok "lista zawiera $p" || bad "brak $p na listach"
done

# One version everywhere.
[[ $version =~ ^[0-9]+(\.[0-9]+)+$ ]] && ok "VERSION=$version" || bad "VERSION: $version"
for f in grub.cfg branding.sh Start-Piorko.cmd $inc/etc/xdg/kcm-about-distrorc \
         $inc/usr/local/bin/piorko-info $inc/usr/share/plasma/plasmoids/pl.piorko.menu/metadata.json; do
    other=$(grep -oE '0\.1\.[0-9]+(\.[0-9]+)?' "$f" | grep -vxF "$version" | sort -u | tr '\n' ' ')
    if grep -qF "$version" "$f" && [[ -z $other ]]; then ok "wersja w $f"; else bad "wersja w $f: ${other:-brak $version}"; fi
done
grep -q 'GRUB_DISTRIBUTOR="Piorko Linux"' $inc/etc/default/grub.d/piorko.cfg &&
    grep -q 'efiBootloaderId: "piorko"' fixes.sh && ok "identyfikator EFI = GRUB_DISTRIBUTOR" ||
    bad "identyfikator EFI różni się od GRUB_DISTRIBUTOR"

# Calamares config edits from fixes.sh, on synthetic Debian-like files.
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
printf 'region: "America"\nzone: "New_York"\ngeoip:\n  style: "none"' >"$tmp/locale.conf"
rm -f "$tmp/locale-missing.conf"
printf 'efiBootLoader: "grub"\ninstallEFIFallback: true ' >"$tmp/bootloader.conf"
sed -n '/^locale=/,/^grep -Fxq .*bootloader"$/p' fixes.sh |
    sed -e "s|^locale=.*|locale=$tmp/locale.conf|" -e "s|^bootloader=.*|bootloader=$tmp/bootloader.conf|" \
        -e "s|/etc/default/grub.d/piorko.cfg|$inc/etc/default/grub.d/piorko.cfg|" >"$tmp/edit.sh"
if bash -e "$tmp/edit.sh" && [[ $(grep -c '^region: "Europe"$' "$tmp/locale.conf") == 1 &&
   $(grep -c '^zone: "Warsaw"$' "$tmp/locale.conf") == 1 && $(grep -cE '^(region|zone|timezone):' "$tmp/locale.conf") == 2 &&
   $(grep -c '^efiBootloaderId:' "$tmp/bootloader.conf") == 1 ]] && grep -q '^  style: "none"$' "$tmp/locale.conf" &&
   [[ $(grep -c '^installEFIFallback:' "$tmp/bootloader.conf") == 1 ]] && grep -qx 'installEFIFallback: false' "$tmp/bootloader.conf"; then
    ok "fixes.sh: locale.conf i bootloader.conf"
else bad "fixes.sh: locale.conf i bootloader.conf"; fi
printf 'efiBootLoader: "grub"\n' >"$tmp/bootloader.conf"
sed "s|$tmp/locale.conf|$tmp/locale-missing.conf|" "$tmp/edit.sh" >"$tmp/edit2.sh"
if bash -e "$tmp/edit2.sh" && grep -qx 'region: "Europe"' "$tmp/locale-missing.conf" &&
   grep -qx 'zone: "Warsaw"' "$tmp/locale-missing.conf"; then
    ok "fixes.sh: brak locale.conf w Debianie"
else bad "fixes.sh: brak locale.conf w Debianie"; fi

# Installer sequence and welcome page edits from fixes.sh.
cat >"$tmp/settings.conf" <<'CONF'
---
sequence:
- show:
  - welcome
  - locale
  - keyboard
  - partition
  - users
  - summary
- exec:
  - partition
  - keyboard
  - bootloader
  - packages
  - plymouthcfg
- show:
  - finished
branding: piorko
CONF
printf 'requirements:\n    requiredStorage:    15\n    check:\n        - storage\n        - power\n    required:\n        - storage\n' >"$tmp/welcome.conf"
sed -n '/^settings=/,/internetCheckUrl: http:\/\/deb.debian.org\/debian\/. "\$welcome"$/p' fixes.sh |
    sed -e "s|^settings=.*|settings=$tmp/settings.conf|" -e "s|^welcome=.*|welcome=$tmp/welcome.conf|" \
        -e "s|/etc/calamares/modules/netinstall.conf|$inc/etc/calamares/modules/netinstall.conf|" >"$tmp/seq.sh"
if [[ $(wc -l <"$tmp/seq.sh") -gt 10 ]] && bash -e "$tmp/seq.sh" && bash -e "$tmp/seq.sh" &&
   [[ $(tr '\n' ' ' <"$tmp/settings.conf") == *"- keyboard   - netinstall   - partition"*"- bootloader   - piorko-boot   - piorko-apt-prep   - packages   - piorko-apt-done   - plymouthcfg"* ]] &&
   [[ $(grep -c . "$tmp/settings.conf") == 22 ]] &&
   [[ $(sed -n '/check:/,/required:/p' "$tmp/welcome.conf" | grep -c -- '- internet') == 1 ]] &&
   [[ $(sed -n '/required:/,$p' "$tmp/welcome.conf" | grep -c -- '- internet') == 0 ]]; then
    ok "fixes.sh: strona dodatków i sprawdzanie internetu"
else bad "fixes.sh: strona dodatków i sprawdzanie internetu"; fi
# netinstall groups must stay optional and list packages from the lists' format.
ni=$inc/etc/calamares/modules/netinstall.conf
if [[ $(grep -c '^    - name:' "$ni") == 3 && $(grep -c '^      critical: false$' "$ni") == 3 &&
      $(grep -c '^      selected: false$' "$ni") == 3 ]] && grep -qx 'groupsUrl: local' "$ni" &&
   ! grep -E '^          - ' "$ni" | awk '{print $2}' | grep -vE '^[a-z0-9][a-z0-9+.-]+$' >/dev/null; then
    ok "netinstall.conf: trzy opcjonalne grupy"
else bad "netinstall.conf: trzy opcjonalne grupy"; fi
grep -qx 'command:    "/usr/lib/piorko/calamares-boot"' "$inc/usr/lib/calamares/modules/piorko-boot/module.desc" &&
    grep -q 'calamares-boot' $inc/usr/lib/piorko/calamares-apt && ok "moduł piorko-boot" || bad "moduł piorko-boot"
for m in prep done; do
    grep -qx "command:    \"/usr/lib/piorko/calamares-apt $m\"" "$inc/usr/lib/calamares/modules/piorko-apt-$m/module.desc" &&
        ok "moduł piorko-apt-$m" || bad "moduł piorko-apt-$m"
done
grep -qx 'Exec=plasma-discover --mode Update' $inc/usr/share/applications/piorko-aktualizacje.desktop &&
    ok "skrót Aktualizacje systemu" || bad "skrót Aktualizacje systemu"
grep -q 'Plymouth.SetMessageFunction(message);' $inc/usr/share/plymouth/themes/piorko/piorko.script &&
    ok "Plymouth pokazuje komunikaty" || bad "Plymouth nie pokazuje komunikatów"
# The prompt must reach Plymouth before systemd-shutdown, where only its fd escrow is left.
unit=$inc/usr/lib/systemd/system/piorko-medium.service
if grep -qx 'ExecStart=/usr/lib/systemd/system-shutdown/piorko-medium.shutdown message' "$unit" &&
   grep -qx 'WantedBy=final.target' "$unit" && grep -qx 'Before=final.target' "$unit" &&
   grep -q 'piorko-medium.service' prepare.sh && grep -q 'final.target.wants/piorko-medium.service' $inc/usr/lib/piorko/calamares-apt; then
    ok "usługa piorko-medium"
else bad "usługa piorko-medium"; fi
# Only piorko-medium waits for Enter; live-tools would wait on a hidden console.
pm=$inc/usr/lib/systemd/system-shutdown/piorko-medium.shutdown
if grep -qx 'LIVE_MEDIUM_EJECT_VERBOSE="false"' $inc/etc/live/tools.conf &&
   grep -q 'etc/live/tools.conf' $inc/usr/lib/piorko/calamares-apt &&
   grep -q 'slaves' "$pm" && grep -q 'backing_file' "$pm" && ! grep -q 'for opt in.*findiso' "$pm"; then
    ok "piorko-medium: Ventoy, findiso i jedno czekanie na Enter"
else bad "piorko-medium: Ventoy, findiso i jedno czekanie na Enter"; fi

# GRUB: menu name, one splash (Calamares adds it), other systems in the menu.
mkdir -p "$tmp/grub.d"
cp $inc/etc/grub.d/10_piorko "$tmp/grub.d/"
printf '%s\n' "echo \"menuentry 'Piorko Linux GNU/Linux' --class piorko {\"" \
    "echo \"submenu 'Advanced options for Piorko Linux GNU/Linux' {\"" >"$tmp/grub.d/10_linux"
out=$(sh "$tmp/grub.d/10_piorko")
if [[ $out == *"menuentry 'Piórko Linux' --class piorko {"*"submenu 'Advanced options for Piórko Linux' {"* &&
      $out != *GNU/Linux* ]] && grep -q 'dpkg-statoverride --update --add root root 0644 /etc/grub.d/10_linux' fixes.sh &&
   grep -q '|./etc/grub.d/\*) mode=0755' branding.sh; then
    ok "GRUB: nazwa Piórko Linux"
else bad "GRUB: nazwa Piórko Linux"; fi
cfg=$inc/etc/default/grub.d/piorko.cfg
grep -qx 'GRUB_DISABLE_OS_PROBER=false' "$cfg" && ! grep -q splash "$cfg" &&
    ok "GRUB: os-prober i jedno splash" || bad "GRUB: os-prober i jedno splash"
# Secure Boot: signed shim and GRUB on the medium; shim on the installed removable path.
if grep -q 'bash /recipe/iso.sh /image' build.sh && ! grep -q mkrescue build.sh &&
   grep -q 'shimx64.efi.signed' iso.sh && grep -q 'gcdx64.efi.signed' iso.sh && grep -q '/.disk/info' iso.sh &&
   grep -q 'boot_hybrid.img' iso.sh && grep -q 'shimx64.efi" "$efi/BOOT/BOOTX64.EFI"' $inc/usr/lib/piorko/calamares-boot &&
   grep -q 'force_efi_extra_removable boolean true' $inc/usr/lib/piorko/calamares-boot; then
    ok "Secure Boot: nośnik i instalacja"
else bad "Secure Boot: nośnik i instalacja"; fi
# Calamares names its target /tmp/calamares-root-XXXXXXXX with letters, digits and "_".
roots_ok=1
for f in bootloader-config.sh $inc/usr/lib/piorko/calamares-apt $inc/usr/lib/piorko/calamares-boot; do
    pat=$(grep -o "sed -n 's|.*|p'" "$f") || { roots_ok=; break; }
    [[ $(printf '/proc\n/tmp/calamares-root-su9_fvah/proc\n' | eval "$pat") == /tmp/calamares-root-su9_fvah ]] || roots_ok=
done
[[ -n $roots_ok ]] && ok "Calamares: katalog celu z podkreślnikiem" || bad "Calamares: katalog celu z podkreślnikiem"
# BIOS: grub-efi-amd64-signed is Protected, and purged packages make dpkg-query fail.
cb=$inc/usr/lib/piorko/calamares-boot
grep -q 'dpkg --purge --force-remove-protected' "$cb" && grep -q 'shim-unsigned' "$cb" &&
    grep -q '2>/dev/null || true; }' "$cb" &&
    ok "Secure Boot: usuwanie pakietów przy BIOS" || bad "Secure Boot: usuwanie pakietów przy BIOS"
# Package updates must not bring Debian's files back over Piórko's.
if grep -q 'piorko_keep /usr/lib/os-release' branding.sh && grep -q 'piorko_keep --copy "${layout#' branding.sh &&
   grep -q 'piorko_keep --copy /usr/share/kglobalaccel/' desktop.sh && ! grep -q kde-original branding.sh; then
    ok "dpkg-divert w branding.sh i desktop.sh"
else bad "dpkg-divert w branding.sh i desktop.sh"; fi
if command -v dpkg-divert >/dev/null && [[ $(id -u) == 0 ]]; then
    dr=$tmp/divert; mkdir -p "$dr/var/lib/dpkg/updates" "$dr/usr/lib"; : >"$dr/var/lib/dpkg/status"
    echo debian >"$dr/usr/lib/x"
    if (root=$dr; source divert.sh; piorko_keep --copy /usr/lib/x; piorko_keep --copy /usr/lib/x) &&
       [[ $(<"$dr/usr/share/piorko/debian/usr/lib/x") == debian && $(<"$dr/usr/lib/x") == debian ]] &&
       [[ $(dpkg-divert --root "$dr" --truename /usr/lib/x) == /usr/share/piorko/debian/usr/lib/x ]]; then
        ok "piorko_keep"
    else bad "piorko_keep"; fi
else skip "piorko_keep (wymaga dpkg-divert i roota)"; fi

# GPU generator: only one Radeon HD 8550G on radeon gets QPainter.
gen=$inc/usr/lib/systemd/user-generators/60-piorko-gpu
gpu() {  # gpu <name> <uevent>... ; prints whether the drop-in was written
    local d="$tmp/gpu-$1"; shift; local i=0
    for u in "$@"; do mkdir -p "$d/sys/card$i/device"; printf '%b' "$u" >"$d/sys/card$i/device/uevent"; i=$((i+1)); done
    sed "s|/sys/class/drm|$d/sys|g" "$gen" >"$d/gen"; sh "$d/gen" "$d/out" && [[ -f $d/out/plasma-kwin_wayland.service.d/60-piorko-gpu.conf ]]
}
gpu hp 'DRIVER=radeon\nPCI_ID=1002:990D\n' && ok "generator GPU: HP" || bad "generator GPU: HP"
gpu dual 'DRIVER=radeon\nPCI_ID=1002:990D\n' 'DRIVER=i915\nPCI_ID=8086:1111\n' && bad "generator GPU: dwie karty" || ok "generator GPU: dwie karty"
gpu amdgpu 'DRIVER=amdgpu\nPCI_ID=1002:990D\n' && bad "generator GPU: amdgpu" || ok "generator GPU: amdgpu"
gpu intel 'DRIVER=i915\nPCI_ID=8086:1111\n' && bad "generator GPU: Intel" || ok "generator GPU: Intel"

# Menu tile layout.
if command -v node >/dev/null; then
    node tests/tiles.test.js && ok "Tiles.js" || bad "Tiles.js"
else skip "Tiles.js (brak node)"; fi

# Linux-only checks.
if [[ -n $py ]] && "$py" -c 'import fcntl' 2>/dev/null; then
    "$py" test-jasnosc.py >/dev/null && ok "test-jasnosc.py" || bad "test-jasnosc.py"
else skip "test-jasnosc.py (wymaga Linuksa)"; fi
if [[ -n $py ]] && "$py" -c 'import ctypes; ctypes.CDLL("libpwquality.so.1")' 2>/dev/null &&
   [[ -s /var/cache/cracklib/cracklib_dict.pwd ]]; then
    "$py" check-passwords.py >/dev/null && ok "check-passwords.py" || bad "check-passwords.py"
else skip "check-passwords.py (wymaga libpwquality i słownika)"; fi

echo "Błędy: $fails, pominięte: $skips"
(( fails == 0 ))
