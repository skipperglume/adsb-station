# Linux command reference

Run these on the Pi. Press Ctrl+C to leave a live view.

| Purpose | Command |
| --- | --- |
| OS and architecture | `cat /etc/os-release` and `dpkg --print-architecture` |
| Package versions | `dpkg-query -W rtl-sdr librtlsdr0 librtlsdr-dev` |
| USB inventory and driver tree | `lsusb` and `lsusb -t` |
| Watch hardware events | `sudo journalctl -kf` |
| Group access | `id` and `getent group plugdev` |
| Find active radio programs | `pgrep -af 'readsb\|dump1090\|rtl_test\|sdrpp'` |
| Check linked libraries | `ldd /usr/local/bin/adsb-readsb` |
| Inspect installed unit and overrides | `systemctl cat adsb-station` |
| Check boot startup | `systemctl is-enabled adsb-station` |
| Check current state | `systemctl status adsb-station --no-pager` |
| Follow decoder log | `journalctl -fu adsb-station` |
| Release the radio | `sudo systemctl stop adsb-station` |
| Resume decoding | `sudo systemctl start adsb-station` |
| Apply receiver settings | `sudo systemctl restart adsb-station` |
| Inspect listening TCP sockets | `sudo ss -ltnp` |
| Inspect current data | `jq . /run/adsb-station/aircraft.json` |
| CPU, RAM and disk | `top`, `free -h`, `df -h /` |
| CPU temperature | `vcgencmd measure_temp` |

Use [troubleshooting](troubleshooting.md) for the next step when a check fails.
