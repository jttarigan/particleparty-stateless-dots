#!/bin/bash
# Stop one device's chain2 cleanly for another lab job's quiet Mac: from SOFT on, stop as soon as a launch ends
# (new row in the newest launches.csv of TAG); at HARD stop whatever runs.   stopper.sh TAG
set -uo pipefail
cd .
TAG=$1
ep() { TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "2026-11-28 $1" +%s; }
SOFT=$(ep 18:55); HARD=$(ep 19:04)
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
rows() { local f; f=$(ls -t results/android/series-20261128T1[1-9]*-"$TAG"-*/launches.csv 2>/dev/null | head -1); [ -n "$f" ] && echo "$f $(wc -l < "$f")" || echo "none 0"; }
stopnow() {
    echo "[$(wib)] $TAG stop ($1)"
    pkill -TERM -f "scratchpad/chain2.sh [^ ]* $TAG "; sleep 1
    pkill -TERM -f "android_series.sh [^ ]* $TAG "; sleep 2
    for p in $(pgrep -f "android_eval.sh .*$TAG-"); do pkill -TERM -P "$p"; kill -TERM "$p" 2>/dev/null; done
    sleep 3; echo "[$(wib)] left: $(pgrep -fl "$TAG" | grep -E 'chain2|android_(series|eval)' | wc -l | tr -d ' ') processes"
    exit 0
}
while [ "$(date +%s)" -lt "$SOFT" ]; do sleep 5; done
start=$(rows)
echo "[$(wib)] $TAG soft window, at $start"
while :; do
    pgrep -f "scratchpad/chain2.sh [^ ]* $TAG " > /dev/null || { echo "[$(wib)] $TAG chain already ended"; exit 0; }
    [ "$(rows)" != "$start" ] && stopnow "launch boundary"
    [ "$(date +%s)" -ge "$HARD" ] && stopnow "hard stop"
    sleep 2
done
