#!/usr/bin/env bash
# Restore the logind drop-in state saved by 3-use-hibernate.sh.
set -euo pipefail
(( EUID == 0 )) || { echo "Run with sudo: $0" >&2; exit 1; }
conf=/etc/systemd/logind.conf.d/90-mt7921-hibernate.conf
state=/var/lib/mt7921-linux-fix/hibernate
[[ -f "$state" ]] || { echo "No backup at $state" >&2; exit 1; }
if grep -qx existed "$state"; then
    cp -a "$state.conf-backup" "$conf"
else
    rm -f "$conf"
fi
rm -f "$state" "$state.conf-backup"
systemctl restart systemd-logind
echo "Restored the previous systemd-logind drop-in state."
