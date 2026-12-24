# Troubleshooting

Work from USB toward decoded data. Stop `adsb-station` before direct radio tests and start it again afterward.

| Symptom | Check and action |
| --- | --- |
| No Realtek entry in `lsusb` | Reconnect directly to a different port. Watch `sudo journalctl -kf` during insertion. Try a known good supply and remove unpowered hubs. |
| Device visible, access denied | Check `id -nG`, `getent group plugdev` and `ls -l /dev/bus/usb/BBB/DDD` using the bus and device numbers from `lsusb`. Sign out and reconnect after driver installation. Avoid running the GUI as root. |
| USB claim error -6 or busy | Quit SDR++, rtl_test and other decoders. Use `sudo fuser -v /dev/bus/usb/BBB/DDD` if available. Check `lsusb -t` for a DVB driver. |
| No V4 detection or wrong tuning | Check `type -a rtl_test` and `ldd /usr/local/bin/adsb-readsb`. Remove conflicting source installs using their own uninstall procedure, then reinstall `rtl-sdr librtlsdr0` with APT. |
| Repeated lost samples or USB resets | Disconnect other high-bandwidth peripherals, try a short cable and check power and CPU load. On Pi OS, `vcgencmd get_throttled` returning `0x0` means no reported throttling flags. |
| Service restarts or JSON missing | Inspect `journalctl -u adsb-station -b`. Check device selection, group permissions and occupied TCP ports. Remove invalid overrides and restart. The runtime directory exists only while the unit is running. |
| Empty tracks despite a passing replay | Check the antenna connector, vertical orientation, cable loss and line of sight. Try different gain settings and wait for traffic. A 1090 MHz setup cannot receive 978 MHz UAT. |
| SDR++ missing source or blank window | Use a local desktop session. Check the RTL-SDR module in Module Manager and inspect terminal errors. Check for missing libraries with `ldd /usr/lib/sdrpp/plugins/rtl_sdr_source.so`. |
| APT or build failure | Check `df -h /`, `free -h` and the [platform checks](compatibility.md). If the compiler was killed for memory pressure, change `-j2` to `-j1` and retry. Never mix Bookworm packages into Trixie to satisfy a dependency. |

## If the kernel claims the receiver

Only if `lsusb -t` shows `dvb_usb_rtl28xxu` on this dongle and the stream fails, consider disabling automatic loading. This affects **all** DVB TV devices using that module. Skip this step if you need them. Check for existing rules first.

```bash
grep -R rtl28xxu /etc/modprobe.d /usr/lib/modprobe.d
echo 'blacklist dvb_usb_rtl28xxu' | sudo tee /etc/modprobe.d/adsb-station.conf
sudo reboot
```

After reboot stop any running decoder and retry [verification](usb.md). To undo your new rule, remove only `/etc/modprobe.d/adsb-station.conf` and reboot.
