nmcli device status
sudo wpa_cli -i wlan0 set bss_transition 0
sudo wpa_cli -i wlan0 scan_interval 300

# nmcli device wifi list
# nmcli connection modify "YOUR_WIFI_NAME" 802-11-wireless.bssid AA:BB:CC:DD:EE:FF
# nmcli connection modify "OTHER_WIFI_NAME" connection.autoconnect no
# nmcli connection up "YOUR_WIFI_NAME"
# nmcli connection modify "YOUR_WIFI_NAME" 802-11-wireless.powersave 2
