# Connect and verify the Blog V4

Connect the antenna to the SMA input without forcing the threads. Start with a passive vertical antenna near a window with a clear view of the horizon. Keep coax short at 1090 MHz. A simple quarter-wave element is about 6.9 cm with a suitable ground plane. Leave bias power off. Plug the V4 directly into the Pi, away from noisy accessories.

## Install the USB driver and utilities

```bash
bash scripts/setup.sh driver
```

This installs `rtl-sdr`, `librtlsdr0` and `usbutils` and adds your account to `plugdev`. Log out of all sessions and back in, then unplug and reconnect the receiver. Rebooting is another option.

```bash
id -nG
lsusb
lsusb -t
ldd "$(command -v rtl_test)" | grep rtlsdr
```

Look for `plugdev`, a Realtek device (often `0bda:2838` or RTL2838 DVB-T) and a system library path. The USB name alone cannot identify a V4. A library under `/usr/local` may shadow the packaged driver.

## Stream samples

Close SDR++. If the station is already installed run `sudo systemctl stop adsb-station` first. Run `bash scripts/verify.sh` or perform the checks manually.

```bash
lsusb
rtl_test -d 0 -s 2400000
```

For the manual test use Ctrl+C after 15–30 seconds. Expect a device listing, tuner detection (often R828D), a Blog V4 indication and continuous sampling at 2.4 MS/s. An initial transient differs from repeated lost samples. The script times the stream and reports early exits. Inspect its output for loss even on success. The `-t` option is a tuner benchmark and is unnecessary here.

Restart an installed station with `sudo systemctl start adsb-station`. If the stream fails, use the [USB checklist](troubleshooting.md) before installing more software.
