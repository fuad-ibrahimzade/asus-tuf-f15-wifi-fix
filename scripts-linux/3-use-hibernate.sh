#!/usr/bin/env bash
# Configure systemd-logind to hibernate on lid/power/sleep buttons and after idle.
# Desktop environments may override these actions; verify behavior on your system.
set -euo pipefail
(( EUID == 0 )) || { echo "Run with sudo: $0" >&2; exit 1; }
conf=/etc/systemd/logind.conf.d/90-mt7921-hibernate.conf
state=/var/lib/mt7921-linux-fix/hibernate
mkdir -p "$(dirname "$state")"
chmod 700 "$(dirname "$state")"
[[ ! -e "$state" ]] || { echo "Backup already exists at $state; keeping original." >&2; exit 1; }
{
    if [[ -e "$conf" ]]; then
        echo existed
        cp -a "$conf" "$state.conf-backup"
    else
        echo absent
    fi
} > "$state"
mkdir -p "$(dirname "$conf")"
cat > "$conf" <<'EOF'
# Created by scripts-linux/3-use-hibernate.sh
[Login]
HandleLidSwitch=hibernate
HandlePowerKey=hibernate
HandleSuspendKey=hibernate
IdleAction=hibernate
IdleActionSec=30min
EOF
chmod 644 "$conf"
systemctl restart systemd-logind
cat <<EOF
Configured systemd-logind hibernate actions. A desktop environment may override some
button/lid behavior. Confirm hibernation works with: systemctl hibernate
Previous drop-in state saved at $state; undo with 3-undo-hibernate.sh.
EOF
