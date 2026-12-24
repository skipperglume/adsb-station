#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
die() { echo "$*" >&2; exit 1; }
[[ $EUID != 0 ]] || die 'Run as your regular Pi user. The installer uses sudo when needed.'
. /etc/os-release
[[ ${VERSION_CODENAME:-} == trixie && $(dpkg --print-architecture) == arm64 ]] ||
    die 'Requires Debian 13 Trixie arm64 userland.'
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
packages() {
    sudo apt-get update
    sudo apt-get --no-remove install "$@"
}
driver_check() {
    local version
    # shellcheck disable=SC2016
    version=$(dpkg-query -W -f='${Version}' librtlsdr0)
    dpkg --compare-versions "$version" ge 2.0.2 || die 'Need librtlsdr0 >= 2.0.2'
}
case ${1:-} in
driver)
    packages rtl-sdr librtlsdr0 usbutils
    driver_check
    sudo usermod -aG plugdev "$(id -un)"
    echo 'Sign out and back in, then reconnect the receiver and run bash scripts/verify.sh.'
    ;;
decoder)
    packages build-essential git ca-certificates pkg-config libncurses-dev zlib1g-dev libzstd-dev librtlsdr-dev libusb-1.0-0-dev jq netcat-openbsd
    driver_check
    rev=e970d08b560a0d87dd515571865d07a401907f86
    git init -q "$work/src"
    git -C "$work/src" fetch --depth=1 https://github.com/wiedehopf/readsb.git "$rev"
    git -C "$work/src" checkout --detach FETCH_HEAD
    [[ $(git -C "$work/src" rev-parse HEAD) == "$rev" ]] || die 'Unexpected revision'
    make -C "$work/src" -j2 RTLSDR=yes readsb
    readelf -d "$work/src/readsb" | grep 'Shared library: \[librtlsdr.so.0\]' || die 'No RTL-SDR support'
    sudo install -m755 "$work/src/readsb" /usr/local/bin/adsb-readsb.new
    sudo mv -f /usr/local/bin/adsb-readsb.new /usr/local/bin/adsb-readsb
    sudo install -m644 "$root/config/adsb-station.service" /etc/systemd/system/
    sudo systemctl daemon-reload
    sudo systemctl enable adsb-station
    sudo systemctl restart adsb-station
    echo 'Check the journal and aircraft.json as described in docs/decoding.md.'
    ;;
sdrpp)
    packages curl ca-certificates binutils librtlsdr0
    driver_check
    deb=$work/sdrpp.deb
    curl -fL --proto '=https' --proto-redir '=https' https://github.com/AlexandreRouma/SDRPlusPlus/releases/download/nightly/sdrpp_debian_trixie_aarch64.deb -o "$deb"
    [[ $(dpkg-deb -f "$deb" Package) == sdrpp ]] || die 'Unexpected package'
    dpkg-deb -x "$deb" "$work/check"
    plugin=$work/check/usr/lib/sdrpp/plugins/rtl_sdr_source.so
    for bin in "$work/check/usr/bin/sdrpp" "$plugin"; do
        readelf -h "$bin" | grep -E 'Machine: +AArch64' || die 'Expected ARM64 executable and RTL-SDR module'
    done
    readelf -d "$plugin" | grep 'Shared library: \[librtlsdr.so.0\]' || die 'Unexpected RTL-SDR ABI'
    sha256sum "$deb"
    chmod 711 "$work"
    chmod 644 "$deb"
    sudo apt-get --no-remove -s install "$deb"
    read -rp 'Install this upstream nightly with root privileges? [y/N] ' answer
    [[ $answer == y || $answer == Y ]] || exit 1
    sudo apt-get --no-remove install "$deb"
    ;;
*) die 'Usage: bash scripts/setup.sh driver|decoder|sdrpp' ;;
esac
