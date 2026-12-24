# Check the platform

Use [Raspberry Pi Imager](https://www.raspberrypi.com/software/) to install Raspberry Pi OS 64-bit. Select the Trixie release. On the Pi run

```bash
cat /etc/os-release
dpkg --print-architecture
uname -m
tr -d '\0' </proc/device-tree/model
sudo apt update
apt-cache policy rtl-sdr librtlsdr0 librtlsdr-dev readsb
```

Expect `VERSION_CODENAME=trixie`, `arm64`, `aarch64` and Raspberry Pi 400. A 64-bit kernel can run 32-bit userspace, so check dpkg too. Stop if APT has no candidate or proposes libraries from another Debian release. The installer checks codename and dpkg architecture.

## Evidence and limits

* The [Debian Trixie ARM64 index](https://deb.debian.org/debian/dists/trixie/main/binary-arm64/Packages.xz) lists the build dependencies and [rtl-sdr](https://packages.debian.org/trixie/rtl-sdr). The inspected `librtlsdr0` 2.0.2-2+b1 contains Blog V4 detection and a plugdev udev rule for 0bda:2838. Use one APT-managed driver stack.
* The [Debian readsb](https://packages.debian.org/trixie/readsb) ARM64 build `3.14.1630+git20240609.adc080d-1` lacks an RTL-SDR library dependency despite its sample receiver settings. This project builds [readsb 3.16.22](https://github.com/wiedehopf/readsb/tree/e970d08b560a0d87dd515571865d07a401907f86) with `RTLSDR=yes` and checks the linked library.
* The [SDR++ nightly](https://github.com/AlexandreRouma/SDRPlusPlus/releases/tag/nightly) Trixie aarch64 package inspected here contains AArch64 code despite its `Architecture: all` label. Its RTL-SDR module links to `librtlsdr.so.0`. Its declared dependencies are available in Trixie ARM64. Nightlies change. The installer checks the downloaded files and asks APT to simulate installation on your Pi.

The pinned decoder was cross-compiled against Debian 13 ARM64 libraries and run under QEMU. It parsed the service options and decoded an example message pair. Physical USB streaming, Raspberry Pi OS service startup, desktop graphics and over-the-air reception still require the [Pi checks](usb.md). Debian package inspection cannot establish those results.
