# Run readsb at boot

Finish the [driver and USB checks](usb.md). Close SDR++ and any manual tests. If an older `readsb` or `dump1090` service is installed, check which radio it owns before stopping it. Two decoders cannot share device 0.

```bash
bash scripts/setup.sh decoder
systemctl is-enabled adsb-station
systemctl status adsb-station --no-pager
journalctl -u adsb-station -b -n 40 --no-pager
```

The installer fetches the [pinned source](compatibility.md), builds with `make -j2 RTLSDR=yes readsb` as your user, verifies the library link and installs `/usr/local/bin/adsb-readsb`. It installs and enables the [systemd unit](../config/adsb-station.service) and restarts it. Expect a stable active service and a fresh `/run/adsb-station/aircraft.json`. A restart loop means startup failed.

## Receiver settings

The unit runs with a dynamic account and supplementary `plugdev` access. It selects the RTL-SDR backend first, then device 0, 1090000000 Hz and automatic gain. It updates JSON every second. TCP ports 30002 (raw AVR) and 30003 (decoded SBS) bind to 127.0.0.1. No input port or external feeder is required.

To override the defaults use `sudoedit /etc/default/adsb-station` and enter, for example,

```ini
DEVICE=0
GAIN=38.6
```

Use a unique receiver serial in place of the index if attaching multiple radios. Compare valid message counts over similar traffic intervals before and after each gain change. High gain may overload the receiver near a transmitter. Set `GAIN=auto` to restore automatic gain.

```bash
sudo systemctl restart adsb-station
systemctl show adsb-station -p NRestarts
ss -ltn | grep -E ':(30002|30003) '
```

For foreground troubleshooting stop the service and run the binary directly. Press Ctrl+C before restarting the service.

```bash
sudo systemctl stop adsb-station
adsb-readsb --device-type rtlsdr --device 0 --freq 1090000000 --gain auto --interactive
sudo systemctl start adsb-station
```

## Maintenance

APT updates the driver libraries. The source-built decoder stays pinned. Review changes before updating the commit in [setup.sh](../scripts/setup.sh). Rerunning the decoder step replaces the installed binary and unit, preserving the environment file. Keep service customizations in `systemctl edit adsb-station` drop-ins.

To remove only this station, first save any runtime JSON you need. Stopping clears the runtime directory.

```bash
sudo systemctl disable --now adsb-station
sudo rm /etc/systemd/system/adsb-station.service /usr/local/bin/adsb-readsb
sudo systemctl daemon-reload
```

This leaves packages and your optional settings file in place. If installed, SDR++ can be removed separately with `sudo apt remove sdrpp`.
