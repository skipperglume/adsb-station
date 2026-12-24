# Inspect 1090 MHz with SDR++

Use the Pi desktop. This step is optional and independent of readsb. After [USB verification](usb.md), run

```bash
bash scripts/setup.sh sdrpp
```

The script downloads `sdrpp_debian_trixie_aarch64.deb` from the [upstream nightly release](https://github.com/AlexandreRouma/SDRPlusPlus/releases/tag/nightly). It prints the SHA-256 for your records. A locally computed hash alone does not authenticate a package. Review the source and simulated APT changes before approving a third-party package that installs as root. If the filename or dependencies change, stop and check upstream.

1. If installed, stop the receiver with `sudo systemctl stop adsb-station`. Launch `sdrpp` in a desktop terminal as your regular user.
2. Select **RTL-SDR** as the source, refresh devices and choose the Blog V4. Set the sample rate to **2.4 MS/s**, direct sampling off, PPM 0 and bias tee off.
3. Disable tuner and RTL AGC for a manual comparison. Start near 35–40 dB gain. Tune **1,090,000,000 Hz** (1090.000 MHz), press Play and mute audio.
4. Adjust waterfall contrast until the noise floor is dark. Look for brief bursts around 1090 MHz. Tune the center to 1089.8 MHz to distinguish a stationary center spike from signals that stay at 1090 MHz.
5. Stop playback and quit SDR++ before starting readsb. If installed, run `sudo systemctl start adsb-station`.

ADS-B uses short digital pulses. Audio demodulation is unnecessary and the waterfall may miss individual bursts. Use [decoded messages](decoding.md) to judge performance. SDR++ gain settings do not carry over to readsb.
