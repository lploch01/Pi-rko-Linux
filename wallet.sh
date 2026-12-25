#!/bin/bash
# Called during image preparation or by aktualizuj-menu.sh as root.
set -euo pipefail
[[ $EUID == 0 ]] || exit 1
cfg=/etc/xdg/kwalletrc
pam=/etc/pam.d/sddm
test -f "$pam"
install -d /etc/xdg
if [[ ! -f $cfg ]]; then
    printf '[Wallet]\nEnabled[$i]=false\n' >"$cfg"
    chmod 644 "$cfg"
elif ! grep -Fxq 'Enabled[$i]=false' "$cfg"; then
    kwriteconfig6 --file "$cfg" --group Wallet --key Enabled false
    sed -i '/^\[Wallet\]$/,/^\[/s/^Enabled=false$/Enabled[$i]=false/' "$cfg"
fi
grep -Fxq 'Enabled[$i]=false' "$cfg"
# Only SDDM's two optional wallet hooks. Keep all login checks in place.
sed -Ei '/^-?(auth|session)[[:space:]]+optional[[:space:]]+pam_kwallet5\.so([[:space:]]|$)/s/^/# piorko-wallet /' "$pam"
