#!/usr/bin/env bash
# Feed the example CPR pair from The 1090 Megahertz Riddle to an isolated decoder.
set -euo pipefail
tmp=$(mktemp -d)
# shellcheck disable=SC2317
cleanup() {
    if [[ -n ${pid:-} ]]; then
        kill "$pid" 2>/dev/null || true
        wait "$pid" || true
    fi
    rm -rf -- "$tmp"
}
trap cleanup EXIT
"${READSB:-/usr/local/bin/adsb-readsb}" --json-reliable=-1 --quiet --net --net-bind-address 127.0.0.1 \
    --net-ri-port 31001 --write-json "$tmp" --write-json-every 1 &
pid=$!
for _ in {1..10}; do
    sleep 1
    kill -0 "$pid"
    if [[ -s $tmp/aircraft.json ]] && jq -e '.aircraft[] | select(.hex=="40621d" and .alt_baro==38000 and .lat>52 and .lat<53 and .lon>3 and .lon<5)' "$tmp/aircraft.json"; then
        exit 0
    fi
    printf '*8D40621D58C382D690C8AC2863A7;\n*8D40621D58C386435CC412692AD6;\n' > /dev/tcp/127.0.0.1/31001 || true
done
echo 'No matching aircraft decoded within 10 seconds.' >&2
exit 1
