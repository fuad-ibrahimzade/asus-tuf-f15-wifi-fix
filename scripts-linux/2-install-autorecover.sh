#!/usr/bin/env bash
# Install a root-owned systemd timer that checks for recent MT7921 kernel errors.
set -euo pipefail
(( EUID == 0 )) || { echo "Run with sudo: $0" >&2; exit 1; }
source_script="$(cd -- "$(dirname -- "$0")" && pwd)/wifi-autorecover.sh"
[[ -f "$source_script" ]] || { echo "Missing $source_script" >&2; exit 1; }
install -d -m 755 /usr/local/libexec
install -o root -g root -m 755 "$source_script" /usr/local/libexec/mt7921-autorecover.sh

cat > /etc/systemd/system/mt7921-autorecover.service <<'EOF'
[Unit]
Description=Check and recover MediaTek MT7921 Wi-Fi after kernel errors

[Service]
Type=oneshot
ExecStart=/usr/local/libexec/mt7921-autorecover.sh
EOF
cat > /etc/systemd/system/mt7921-autorecover.timer <<'EOF'
[Unit]
Description=Periodically check for MT7921 Wi-Fi driver failures

[Timer]
OnBootSec=2min
OnUnitActiveSec=1min
Unit=mt7921-autorecover.service

[Install]
WantedBy=timers.target
EOF
chmod 644 /etc/systemd/system/mt7921-autorecover.{service,timer}
systemctl daemon-reload
systemctl enable --now mt7921-autorecover.timer
echo "Installed and enabled mt7921-autorecover.timer. Log: /var/log/mt7921-autorecover.log"
