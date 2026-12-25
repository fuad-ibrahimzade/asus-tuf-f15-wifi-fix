#!/usr/bin/env bash
# Remove the systemd timer and installed recovery helper.
set -euo pipefail
(( EUID == 0 )) || { echo "Run with sudo: $0" >&2; exit 1; }
systemctl disable --now mt7921-autorecover.timer 2>/dev/null || true
rm -f /etc/systemd/system/mt7921-autorecover.{service,timer}
rm -f /usr/local/libexec/mt7921-autorecover.sh
systemctl daemon-reload
echo "Auto-recovery timer and helper removed. Existing log retained at /var/log/mt7921-autorecover.log."
