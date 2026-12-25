# Linux scripts

These Bash scripts are Linux counterparts to the PowerShell scripts in `scripts/`. They target systems with the MediaTek MT7921 PCI ID `14c3:7961`; they have not been validated on every distribution or kernel. Run privileged scripts with `sudo`.

| Script | Purpose |
|---|---|
| `1-disable-mt7921-lowpower.sh` | Sets PCI runtime power control to `on` and configures `mt7921e disable_aspm=1` when the running kernel exposes that module parameter. |
| `1-undo.sh` | Restores the saved runtime-power value and modprobe configuration. |
| `2-install-autorecover.sh` | Installs/enables a systemd timer and root-owned recovery helper. |
| `2-uninstall-autorecover.sh` | Removes the timer and helper. |
| `wifi-autorecover.sh` | Checks for recent MT7921 kernel errors, then requests a PCI rescan if the card is missing or toggles NetworkManager Wi-Fi if its interface exists. |
| `3-use-hibernate.sh` | Adds systemd-logind settings to hibernate on lid/power/suspend button and after 30 minutes idle. |
| `3-undo-hibernate.sh` | Restores the previous logind drop-in state. |
| `check-status.sh` | Read-only PCI, driver, runtime power and recent kernel-log status; no root required. |

## Typical use

```bash
./scripts-linux/check-status.sh
sudo ./scripts-linux/1-disable-mt7921-lowpower.sh
# Reboot for the mt7921e module option to take effect.

sudo ./scripts-linux/3-use-hibernate.sh
sudo ./scripts-linux/2-install-autorecover.sh
```

Undo with `sudo ./scripts-linux/1-undo.sh`, `sudo ./scripts-linux/3-undo-hibernate.sh`, and/or `sudo ./scripts-linux/2-uninstall-autorecover.sh`.

The low-power tweak is kernel-dependent and is not guaranteed to prevent disconnects. The recovery timer polls once a minute and only acts when recent matching kernel errors are found; the kernel log pattern differs between versions. Neither a PCI rescan nor a Wi-Fi radio toggle can power-cycle hardware that has dropped off the bus. Hibernate support must be working (including suitable swap/resume configuration), and desktop environments may override logind button behavior. Test `systemctl hibernate` before relying on it.

The scripts save backups under `/var/lib/mt7921-linux-fix/`. The recovery log is `/var/log/mt7921-autorecover.log`.
