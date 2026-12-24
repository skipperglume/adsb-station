# From 1090 MHz pulses to aircraft data

The V4 samples the radio signal. readsb detects Mode S preambles, demodulates pulse-position data, checks frames and combines reports by aircraft address. ADS-B extended squitters often use downlink format 17. Identification, velocity and position arrive in separate messages.

## Check live output

```bash
cd /run/adsb-station
watch -n 2 "jq '{now,messages,tracks:(.aircraft|length)}' aircraft.json"
```

Press Ctrl+C. A changing `now` shows that the writer is running. An increasing `messages` count shows traffic. To list tracks with a position, use

```bash
jq -r '.aircraft[] | select(.lat != null and .lon != null) |
  [.hex,.flight,.alt_baro,.gs,.track,.lat,.lon,.seen] | @tsv' aircraft.json
```

The columns are hexadecimal address, callsign, barometric altitude (feet or `ground`), ground speed (knots), track (degrees), latitude, longitude and seconds since last contact. Missing fields are normal. A callsign may differ from a registration. Airborne global Compact Position Reporting (CPR) usually needs a valid even and odd pair within 10 seconds. Weak signals or filtering can leave a track without coordinates.

## Compare raw and decoded TCP feeds

```bash
nc 127.0.0.1 30002 | head -n 5
nc 127.0.0.1 30003 | head -n 5
```

Raw AVR frames look like `*8D40621D58C382D690C8AC2863A7;`. The leading `8D` encodes DF17 and capability bits, followed by address `40621D`. SBS lines start with fields such as `MSG,3` for airborne position. Blank fields mean that message did not carry the value. Both commands wait for live traffic. Press Ctrl+C to stop.

## Test without a radio

From the repository run `bash scripts/test-decoder.sh`. This starts a separate temporary decoder on loopback TCP 31001 and replays the [example airborne CPR pair](https://mode-s.org/1090mhz/content/ads-b/3-airborne-position.html). Expect address `40621d`, altitude 38000 ft and a position around 52° N, 4° E. Exit status zero means all checks passed.

The test relaxes the position filter only in the temporary process because it repeats two fixed frames. It leaves live service settings and data alone. It exercises message decoding and JSON output, bypassing antenna, USB and RF demodulation.
