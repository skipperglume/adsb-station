#!/usr/bin/env bash
set -euo pipefail
lsusb
if systemctl is-active --quiet adsb-station || systemctl is-active --quiet readsb; then
    echo 'Stop the decoder first. See docs/usb.md.' >&2
    exit 1
fi
echo 'Testing device 0 at 2.4 MS/s for 15 seconds. Check tuner and sample loss below.'
status=0
timeout -k 5s -s INT 15s rtl_test -d 0 -s 2400000 || status=$?
if [[ $status != 124 ]]; then
    echo "Stream did not complete the timed test (status $status)." >&2
    exit 1
fi
echo 'Test interval elapsed. Check above for V4 detection, errors or lost samples.'
