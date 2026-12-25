#!/usr/bin/env bash
# Read-only MT7921 status check; does not require root.
set -u
found=0
for d in /sys/bus/pci/devices/*; do
    [[ -r "$d/vendor" && -r "$d/device" ]] || continue
    [[ "$(<"$d/vendor")" == 0x14c3 && "$(<"$d/device")" == 0x7961 ]] || continue
    found=1
    bdf=${d##*/}
    echo "Wi-Fi card: MediaTek MT7921 (14c3:7961)"
    echo "  PCI address: $bdf"
    if [[ -L "$d/driver" ]]; then echo "  Driver: $(basename "$(readlink -f "$d/driver")")"; else echo '  Driver: (not bound)'; fi
    [[ -r "$d/power/control" ]] && echo "  Runtime power control: $(<"$d/power/control")"
    [[ -r "$d/power/runtime_status" ]] && echo "  Runtime status: $(<"$d/power/runtime_status")"
    [[ -r /sys/module/mt7921e/parameters/disable_aspm ]] && echo "  mt7921e disable_aspm: $(</sys/module/mt7921e/parameters/disable_aspm)"
    if [[ -d "$d/net" ]]; then
        for n in "$d"/net/*; do [[ -e "$n" ]] && echo "  Network interface: ${n##*/}"; done
    else
        echo '  Network interface: (none)'
    fi
done
if (( ! found )); then echo 'No MediaTek MT7921 (14c3:7961) found on the PCI bus.'; fi
if command -v journalctl >/dev/null; then
    count=$(journalctl -k --since '30 days ago' --no-pager 2>/dev/null | grep -Eic 'mt7921e.*(timeout|failed|error|reset|crash)|mt76.*(timeout|failed|error|reset|crash)' || true)
    echo "Recent matching MT7921/mt76 kernel error lines (30 days): $count"
    journalctl -k --since '30 days ago' --no-pager 2>/dev/null | grep -Ei 'mt7921e.*(timeout|failed|error|reset|crash)|mt76.*(timeout|failed|error|reset|crash)' | tail -n 5 | sed 's/^/  /' || true
else
    echo 'journalctl not available; kernel error history unavailable.'
fi
