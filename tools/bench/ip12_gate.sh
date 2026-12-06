#!/bin/zsh
# Gated eval 2 on the iPhone 12: poll the app's power string (one short bench per check), every 5 min while charging
# below the floor, every ~1 min once READY (>= floor on the charger, waiting for the unplug). Starts tools/bench/device_eval2.sh
# on unplugged + >= floor + Low Power off (unplugged below the floor = keep waiting); skips if not started by LAST_START; kills the campaign at HARD_STOP. Then
# terminates the app and checks it's gone. Run under one caffeinate -is.
#   tools/bench/ip12_gate.sh '2026-10-28 01:00' '2026-10-28 01:43' [floor=0.90]     (times WIB)
set -u
UDID=<udid-iphone12>; TAG=ip12-e2
FLOOR=${3:-0.90}
cd "$(dirname "$0")/../.."
LAST_START=$(TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "${1:?last start WIB}" +%s)
HARD_STOP=$(TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "${2:?hard stop WIB}" +%s)
ts() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
ok=0; ready=0
while (( $(date +%s) < LAST_START )); do
  python3 tools/bench/device_sweep.py --udid $UDID --repeat 1 --label $TAG-preflight --dots 2000 --bloom 1 --bench-timeout 180 >/dev/null 2>&1
  pre=$(ls -d results/bench/*-$TAG-preflight | tail -1)
  # summary.csv accumulates on the device across runs with the same label: its last line is this check
  ps=$(grep -ho "thermal=[^|\"]*lowPower=[01]" $pre/summary.csv 2>/dev/null | tail -1)
  echo "[$(ts)] power: ${ps:-none (launch failed: locked?)}"
  b=$(echo "$ps" | sed -n 's/.*battery=\([0-9.]*\).*/\1/p')
  if [[ -n "$b" ]]; then
    if [[ "$ps" == *" unplugged "* ]] && (( b >= FLOOR )); then
      [[ "$ps" == *"lowPower=0"* ]] || { echo "[$(ts)] SKIP: Low Power Mode on"; exit 3; }
      ok=1; break
    fi
    (( b >= FLOOR && ! ready )) && { ready=1; echo "[$(ts)] READY: battery $b on the charger, unplug now"; }
  fi
  (( ready )) && sleep 20 || sleep 270
done
(( ok )) || { echo "[$(ts)] SKIP: not unplugged and started by the last start time"; exit 3; }
echo "[$(ts)] gate passed, campaign starts"
tools/bench/device_eval2.sh $UDID $TAG &
camp=$!
while kill -0 $camp 2>/dev/null; do
  if (( $(date +%s) >= HARD_STOP )); then
    echo "[$(ts)] HARD STOP: killing campaign"
    pkill -P $camp; kill $camp 2>/dev/null; pkill -f "device_sweep.py --udid $UDID" 2>/dev/null
    break
  fi
  sleep 10
done
wait $camp 2>/dev/null
pid=$(xcrun devicectl device info processes --device $UDID 2>/dev/null | grep -i particleparty | awk '{print $1}' | head -1)
[[ -n "$pid" ]] && xcrun devicectl device process terminate --device $UDID --pid $pid >/dev/null 2>&1
sleep 3
xcrun devicectl device info processes --device $UDID 2>/dev/null | grep -qi particleparty && echo "[$(ts)] WARNING: app still running" || echo "[$(ts)] app terminated, gone"
echo "[$(ts)] gate script exit"
