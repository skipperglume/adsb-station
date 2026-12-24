# ADS-B station on a Raspberry Pi 400

Receive 1090 MHz aircraft broadcasts with an **RTL-SDR Blog V4** and decode them locally with **readsb**. The station starts at boot, writes aircraft data to JSON and offers two loopback TCP feeds. **SDR++** is optional for inspecting signals on the desktop.

## Start here

Use Raspberry Pi OS **64-bit, Debian 13 (Trixie)**, a stable 5 V / 3 A USB-C supply, a microSD card and a vertically mounted 1090 MHz antenna. Lite works for decoding. Choose Desktop for SDR++. Check the [compatibility notes](docs/compatibility.md) before installing.

```bash
sudo apt update
sudo apt install git ca-certificates
git clone https://github.com/skipperglume/adsb-station.git
cd adsb-station
bash scripts/setup.sh driver
```

Sign out and back in, reconnect the V4, then return to the repository directory. Run each command separately and check the result before continuing.

```bash
bash scripts/verify.sh
bash scripts/setup.sh decoder
bash scripts/test-decoder.sh
jq '.messages, (.aircraft | length)' /run/adsb-station/aircraft.json
```

The test uses recorded example messages in a separate process. **Increasing live message counts** in the last command confirm reception. Allow time for traffic. Only one program can use the V4 at once.

## Guides

| Step | What to check |
| --- | --- |
| [OS and compatibility](docs/compatibility.md) | Architecture, package sources and test coverage |
| [Driver and USB](docs/usb.md) | Antenna, permissions, `lsusb` and `rtl_test` |
| [SDR++](docs/sdrpp.md) | Optional installation and 1090 MHz waterfall |
| [readsb](docs/readsb.md) | Build, systemd, gain, device selection and removal |
| [Aircraft messages](docs/decoding.md) | Raw frames, decoded fields, live JSON and offline testing |
| [Troubleshooting](docs/troubleshooting.md) | Missing devices, USB contention, weak reception and startup failures |
| [Linux commands](docs/commands.md) | Operations and diagnostics |

Review [setup.sh](scripts/setup.sh) and the [service](config/adsb-station.service) before installation. Run scripts as your login user with sudo access. No flight data is uploaded by this setup. Observe local rules for receiving and sharing radio data.
