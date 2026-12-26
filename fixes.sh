#!/bin/bash
set -euo pipefail
[[ -f /recipe/grub.cfg && ( -e /.dockerenv || -f /recipe/.remaster ) ]] || exit 1
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
for pkg in grub-pc grub-efi-amd64; do
    dir=/usr/share/piorko/grub
    for deb in "$dir/${pkg}_"*.deb; do
        [[ ! -f $deb ]] || mv "$deb" "$dir/$pkg.deb"
    done
    test "$(dpkg-deb -f "$dir/$pkg.deb" Version)" = "$(dpkg-query -W -f='${Version}' grub2-common)"
done
install -m755 /recipe/bootloader-config.sh /usr/share/calamares/helpers/calamares-bootloader-config
update-cracklib
test -s /var/cache/cracklib/cracklib_dict.pwd
python3 /recipe/check-passwords.py
install -m755 /recipe/installer-icon.sh /usr/bin/add-calamares-desktop-icon
sh -n /usr/bin/add-calamares-desktop-icon
# Preserve DNS setup but never migrate the Live network profiles.
network=(/usr/lib/*/calamares/modules/networkcfg/main.py)
sed -i 's/for network in os.listdir(source_nm):/for network in ():  # Piorko: skip Live profiles/' "${network[0]}"
grep -q 'Piorko: skip Live profiles' "${network[0]}"
sed -i '/^setRootPassword:/a doAutologin: false' /etc/calamares/modules/users.conf
install -m755 /recipe/debug/raport.sh /usr/local/bin/piorko-raport

# Polish default time zone. Debian ships no locale.conf, so Calamares starts
# from its built-in America/New_York. Other keys keep their defaults.
locale=/etc/calamares/modules/locale.conf
[[ -f $locale ]] || echo '# Piorko: start the installer in Poland.' >"$locale"
sed -Ei -e '/^(region|zone|timezone):/d' -e '$a\' "$locale"
printf 'region: "Europe"\nzone: "Warsaw"\n' >>"$locale"
grep -Fxq 'zone: "Warsaw"' "$locale"

# Debian's grub-efi postinst reinstalls GRUB only in EFI/<first word of
# GRUB_DISTRIBUTOR>, i.e. EFI/piorko. Install there, not in EFI/debian.
bootloader=/etc/calamares/modules/bootloader.conf
test -f "$bootloader"
grep -Fxq 'GRUB_DISTRIBUTOR="Piorko Linux"' /etc/default/grub.d/piorko.cfg
sed -i -e '/^efiBootloaderId:/d' -e '/^installEFIFallback:/d' -e '$a\' "$bootloader"
# Calamares would copy the signed GRUB alone to EFI/BOOT, which does not start
# there; calamares-boot copies shim with it.
printf 'efiBootloaderId: "piorko"\ninstallEFIFallback: false\n' >>"$bootloader"
grep -Fxq 'installEFIFallback: false' "$bootloader" && grep -Fxq 'efiBootloaderId: "piorko"' "$bootloader"
# 10_piorko runs Debian's 10_linux and names the system "Piórko Linux". The
# statoverride keeps 10_linux non-executable across grub-common updates.
test -x /etc/grub.d/10_piorko
dpkg-statoverride --list /etc/grub.d/10_linux >/dev/null ||
    dpkg-statoverride --update --add root root 0644 /etc/grub.d/10_linux
test ! -x /etc/grub.d/10_linux

# Offline APT cannot resolve absent documentation and task packages.
packages=/etc/calamares/modules/packages.conf
cat >"$packages" <<'EOF'
backend: apt
operations:
  - remove:
      - live-boot
      - live-boot-initramfs-tools
      - live-config
      - live-config-systemd
      - live-tools
      - calamares-settings-debian
      - calamares
      - xorriso
      - mtools
EOF
apt-get -s --purge remove $(awk 'NF==2 && $1=="-" && $2!="remove:" {print $2}' "$packages")

# Optional software page (netinstall.conf) like Ubuntu's "download additional
# software". piorko-apt-prep refreshes APT lists around the packages module.
settings=/etc/calamares/settings.conf
if ! grep -Fxq '  - piorko-apt-prep' "$settings"; then
    awk '
        /^- (show|exec):$/ { block = $2; shows += (block == "show:") }
        block == "exec:" && $0 == "  - packages" { print "  - piorko-apt-prep"; print; print "  - piorko-apt-done"; next }
        { print }
        block == "show:" && shows == 1 && $0 == "  - keyboard" { print "  - netinstall" }
    ' "$settings" >"$settings.new"
    mv "$settings.new" "$settings"
fi
# piorko-boot puts shim on the removable EFI path after the bootloader module.
if ! grep -Fxq '  - piorko-boot' "$settings"; then
    awk '/^- (show|exec):$/ { block = $2 } { print } block == "exec:" && $0 == "  - bootloader" { print "  - piorko-boot" }' \
        "$settings" >"$settings.new"
    mv "$settings.new" "$settings"
fi
for module in netinstall piorko-apt-prep packages piorko-apt-done bootloader piorko-boot; do
    test "$(grep -Fxc "  - $module" "$settings")" = 1
done
sed -n '/^- exec:$/,/^- show:$/p' "$settings" | grep -Fx -A2 '  - piorko-apt-prep' | tr -d ' -' | paste -sd, |
    grep -Fxq 'piorkoaptprep,packages,piorkoaptdone'
sed -n '/^- show:$/,/^- exec:$/p' "$settings" | grep -Fx -B1 '  - netinstall' | grep -Fxq '  - keyboard'
sed -n '/^- exec:$/,/^- show:$/p' "$settings" | grep -Fx -A1 '  - bootloader' | grep -Fxq '  - piorko-boot'
test -f /etc/calamares/modules/netinstall.conf
# The welcome page shows whether the installer can download those packages.
welcome=/etc/calamares/modules/welcome.conf
grep -Fxq '        - internet' "$welcome" || sed -i '/^        - power$/a\        - internet' "$welcome"
grep -q '^    internetCheckUrl:' "$welcome" || sed -i '/^requirements:$/a\    internetCheckUrl: http://deb.debian.org/debian/' "$welcome"
test "$(grep -Fxc '        - internet' "$welcome")" = 1
grep -Fxq '    internetCheckUrl: http://deb.debian.org/debian/' "$welcome"
