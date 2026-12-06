#!/bin/zsh
# Evaluations 1 and 2 on an iPad in one unattended slot: preflight (unlocked, unplugged, >= 50 %, Low Power off), the
# eval 1 grid that eval 2 doesn't cover (dot size x resolution x bloom, entity count; stateless), then device_eval2.sh
# (all methods, phases, paced runs). Hard stop at HARD_STOP, then the app is terminated and checked. ~40-45 min on an A12X
# (estimate from the iPhone 12: eval 1 grid ~10 min, eval 2 ~25 min). Run under one caffeinate -is.
#   caffeinate -is tools/bench/ipad_eval.sh <udid> <tag> '<hard stop WIB, YYYY-MM-DD HH:MM>' [WxH]
#   e.g. tools/bench/ipad_eval.sh <udid-ipadpro3> ippro3 '2026-10-28 10:30'            (iPhone 12 size, default)
#        tools/bench/ipad_eval.sh <udid-ipadpro3> ippro3-native '2026-10-28 10:30' 2048x2732
# The iPad Pro is 120 Hz ProMotion: the paced runs' frame logs record the interval; note the display setting with the results.
set -u
UDID=${1:?udid}; TAG=${2:?tag}; export SIZE=${4:-1170x2532}
HARD_STOP=$(TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "${3:?hard stop WIB}" +%s)
cd "$(dirname "$0")/../.."
ts() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
echo "[$(ts)] preflight ($UDID, $TAG, size $SIZE)"
python3 tools/bench/device_sweep.py --udid $UDID --repeat 1 --label $TAG-preflight --dots 2000 --bloom 1 --size $SIZE --bench-timeout 180 || { echo "PREFLIGHT FAILED (locked? unreachable? not installed?)"; exit 2; }
pre=$(ls -d results/bench/*-$TAG-preflight | tail -1)
# summary.csv accumulates on the device across runs with the same label: its last line is this preflight
ps=$(grep -ho "thermal=[^|\"]*lowPower=[01]" $pre/summary.csv | tail -1)
echo "[$(ts)] power: $ps"
b=$(echo "$ps" | sed -n 's/.*battery=\([0-9.]*\).*/\1/p')
[[ -n "$b" ]] || { echo "SKIP: no power string"; exit 3; }
(( b >= 0.50 )) || { echo "SKIP: battery $b < 0.50"; exit 3; }
[[ "$ps" == *" unplugged "* ]] || { echo "SKIP: not unplugged"; exit 3; }
[[ "$ps" == *"lowPower=0"* ]] || { echo "SKIP: Low Power Mode on"; exit 3; }
{
  SWEEP="python3 tools/bench/device_sweep.py --udid $UDID --size $SIZE"
  echo "[$(ts)] eval 1 flow grid"
  eval "$SWEEP --repeat 3 --label $TAG-flow --dots 2000,5000,10000,20000,40000,80000 --dot-size 0.02,0.034,0.06 --res 0.5,1 --bloom 1,0" || echo "FAILED: flow grid"
  echo "[$(ts)] eval 1 entities"
  eval "$SWEEP --repeat 2 --label $TAG-entities --entities 40,100,400,1000 --dots 40000" || echo "FAILED: entities"
  echo "[$(ts)] eval 2"
  tools/bench/device_eval2.sh $UDID $TAG-e2
} &
camp=$!
while kill -0 $camp 2>/dev/null; do
  if (( $(date +%s) >= HARD_STOP )); then
    echo "[$(ts)] HARD STOP: killing the run"
    pkill -P $camp; kill $camp 2>/dev/null; pkill -f "device_eval2.sh $UDID"; pkill -f "device_sweep.py --udid $UDID" 2>/dev/null
    break
  fi
  sleep 10
done
wait $camp 2>/dev/null
pid=$(xcrun devicectl device info processes --device $UDID 2>/dev/null | grep -i particleparty | awk '{print $1}' | head -1)
[[ -n "$pid" ]] && xcrun devicectl device process terminate --device $UDID --pid $pid >/dev/null 2>&1
sleep 3
xcrun devicectl device info processes --device $UDID 2>/dev/null | grep -qi particleparty && echo "[$(ts)] WARNING: app still running" || echo "[$(ts)] app terminated, gone"
echo "[$(ts)] ipad_eval exit"
