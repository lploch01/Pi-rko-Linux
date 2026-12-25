#!/bin/bash
# Non-destructive manual boot test, no host disks attached.
set -euo pipefail
cd "$(dirname "$0")"
name=piorko-$(<VERSION)-amd64
iso="$PWD/out/$name.iso"
(cd out && sha256sum --check "$name.iso.sha256")
args=()
case ${1:-bios} in
    bios) ;;
    uefi)
        vars=$(mktemp)
        trap 'rm -f "$vars"' EXIT
        cp /usr/share/OVMF/OVMF_VARS_4M.fd "$vars"
        args+=(-drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd
               -drive "if=pflash,format=raw,file=$vars")
        ;;
    *) echo "Użycie: $0 [bios|uefi]" >&2; exit 2 ;;
esac
qemu-system-x86_64 -machine q35,accel=kvm:tcg -m 4096 -smp 2 \
    -vga std -nic user,model=virtio-net-pci -boot d -cdrom "$iso" "${args[@]}"
