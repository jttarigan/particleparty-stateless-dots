#!/bin/zsh
# Unattended eval 2 on one iOS device: preflight (one short bench: unlocked, unplugged, >=50 %, Low Power off), then the campaign.
set -u
UDID=${1:?udid}; TAG=${2:?tag}   # e.g. <udid-iphone12> ip12-e2
cd "$(dirname "$0")/../.."
echo "[$(TZ=Asia/Jakarta date '+%H:%M:%S') WIB] preflight"
python3 tools/bench/device_sweep.py --udid $UDID --repeat 1 --label $TAG-preflight --dots 2000 --bloom 1 --bench-timeout 180 || { echo "PREFLIGHT FAILED (locked? unreachable?)"; exit 2; }
pre=$(ls -d results/bench/*-$TAG-preflight | tail -1)
# summary.csv accumulates on the device across runs with the same label: its last line is this preflight
ps=$(grep -ho "thermal=[^|\"]*lowPower=[01]" $pre/summary.csv | tail -1)
echo "power: $ps"
b=$(echo "$ps" | sed -n 's/.*battery=\([0-9.]*\).*/\1/p')
[[ -n "$b" ]] || { echo "SKIP: no power string"; exit 3; }
(( b >= 0.50 )) || { echo "SKIP: battery $b < 0.50"; exit 3; }
[[ "$ps" == *" unplugged "* ]] || { echo "SKIP: not unplugged"; exit 3; }
[[ "$ps" == *"lowPower=0"* ]] || { echo "SKIP: Low Power Mode on"; exit 3; }
tools/bench/device_eval2.sh $UDID $TAG
echo "[$(TZ=Asia/Jakarta date '+%H:%M:%S') WIB] runner exit"
