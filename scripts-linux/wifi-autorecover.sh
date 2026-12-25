#!/usr/bin/env bash
# Conservative recovery helper for systemd timer. Only acts after recent MT7921
# kernel errors; it cannot power-cycle a card that has fallen off the PCIe bus.
set -uo pipefail
log=/var/log/mt7921-autorecover.log
stamp() { date '+%Y-%m-%d %H:%M:%S'; }
logmsg() { printf '%s  %s\n' "$(stamp)" "$*" >> "$log"; }

command -v journalctl >/dev/null || exit 0
if ! journalctl -k --since '-5 minutes' --no-pager 2>/dev/null | grep -Eqi 'mt7921e.*(timeout|failed|error|reset|crash)|mt76.*(timeout|failed|error|reset|crash)'; then
    exit 0
fi
logmsg 'Recent MT7921/mt76 kernel error detected; starting recovery check.'

find_mt7921() {
    local d
    for d in /sys/bus/pci/devices/*; do
        [[ -r "$d/vendor" && -r "$d/device" ]] || continue
        if [[ "$(<"$d/vendor")" == 0x14c3 && "$(<"$d/device")" == 0x7961 ]]; then echo "$d"; return 0; fi
    done
    return 1
}

for attempt in 1 2 3 4 5; do
    dev=$(find_mt7921) || dev=
    if [[ -z "$dev" ]]; then
        logmsg "MT7921 absent from PCI bus (attempt $attempt); requesting PCI rescan."
        printf 1 > /sys/bus/pci/rescan 2>/dev/null || true
    else
        ifaces=()
        for n in "$dev"/net/*; do [[ -e "$n" ]] && ifaces+=("${n##*/}"); done
        if ((${#ifaces[@]})) && command -v nmcli >/dev/null; then
            logmsg "MT7921 present; toggling NetworkManager Wi-Fi radio (attempt $attempt)."
            nmcli radio wifi off >/dev/null 2>&1 || true
            sleep 2
            nmcli radio wifi on >/dev/null 2>&1 || true
        else
            logmsg "MT7921 is on the PCI bus but has no managed network interface (attempt $attempt)."
        fi
    fi
    sleep "$((attempt * 3))"
    dev=$(find_mt7921) || dev=
    if [[ -n "$dev" ]]; then
        logmsg "MT7921 is present after recovery check (attempt $attempt)."
        exit 0
    fi
done
logmsg 'MT7921 did not return; a full shutdown/power-on may be required.'
exit 1
