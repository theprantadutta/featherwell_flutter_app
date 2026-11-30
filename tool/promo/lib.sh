#!/usr/bin/env bash
# Shared helpers for promo recording on the Tab A9 (800x1340): rec_start/rec_stop, branch taps, solver-driven play.
export MSYS_NO_PATHCONV=1
D="${PROMO_DEVICE:-R83X309RLNR}"
OUT="${PROMO_OUT:-$(cygpath -m "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)")/raw}"
mkdir -p "$OUT"

rec_start() { adb -s "$D" shell "screenrecord --bit-rate 8000000 --time-limit 178 /sdcard/promo_$1.mp4" & REC_PID=$!; sleep 1.5; }
rec_stop() { sleep 1; adb -s "$D" shell pkill -INT screenrecord; wait "$REC_PID" 2>/dev/null; sleep 1.5; adb -s "$D" pull "/sdcard/promo_$1.mp4" "$OUT/$1.mp4" >/dev/null && adb -s "$D" shell rm "/sdcard/promo_$1.mp4"; echo "saved $OUT/$1.mp4"; }

# Branch i: even = left, odd = right; rows 105 px apart on the tablet.
branch() { local i=$1 x=540; (( i % 2 == 0 )) && x=260; adb -s "$D" shell input tap $x $((310 + 105 * i)); }

# play "<from>:<to> ..." <seconds between moves>
play() { local pace=$2; for mv in $1; do branch "${mv%:*}"; sleep 0.6; branch "${mv#*:}"; sleep "$pace"; done; }
