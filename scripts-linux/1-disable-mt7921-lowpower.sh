#!/usr/bin/env bash
# Reduce MT7921 PCIe/runtime power saving. This is Linux-specific and is not
# guaranteed to fix a card that disappears from the PCIe bus.
set -euo pipefail

if (( EUID != 0 )); then echo "Run with sudo: $0" >&2; exit 1; fi
state=/var/lib/mt7921-linux-fix/lowpower
conf=/etc/modprobe.d/mt7921e-lowpower.conf
mkdir -p "$(dirname "$state")"
chmod 700 "$(dirname "$state")"

shopt -s nullglob
devices=()
for d in /sys/bus/pci/devices/*; do
    [[ -r "$d/vendor" && -r "$d/device" ]] || continue
    [[ "$(<"$d/vendor")" == 0x14c3 && "$(<"$d/device")" == 0x7961 ]] && devices+=("$d")
done
((${#devices[@]})) || { echo "MT7921 (14c3:7961) not found on the PCI bus." >&2; exit 1; }
[[ -e /sys/module/mt7921e/parameters/disable_aspm ]] || {
    echo "Loaded kernel does not expose mt7921e disable_aspm; no changes made." >&2; exit 1;
}
if [[ -e "$state" ]]; then echo "Backup already exists at $state; keeping original values."; exit 1; fi

{
    printf 'device=%q\n' "${devices[0]}"
    if [[ -r "${devices[0]}/power/control" ]]; then printf 'power_control=%q\n' "$(<"${devices[0]}/power/control")"; else printf 'power_control=%q\n' unavailable; fi
    printf 'config_existed=%q\n' no
} > "$state"
if [[ -e "$conf" ]]; then
    cp -a "$conf" "$state.conf-backup"
    sed -i 's/^config_existed=.*/config_existed=yes/' "$state"
fi
chmod 600 "$state" "$state.conf-backup" 2>/dev/null || chmod 600 "$state"

printf '%s\n' 'options mt7921e disable_aspm=1' > "$conf"
chmod 644 "$conf"
for d in "${devices[@]}"; do
    if [[ -w "$d/power/control" ]]; then echo on > "$d/power/control"; fi
done
echo "Applied runtime power=on and configured mt7921e disable_aspm=1. A reboot/reload may be required for the module option."
echo "Original settings backed up at $state. Undo with 1-undo.sh."
