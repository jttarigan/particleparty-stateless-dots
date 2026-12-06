#!/bin/zsh
# 10-27 night: poll the iPhone 12 until unlocked+unplugged (>=90 %, Low Power off) or 23:15 WIB, then run eval 2 with a
# hard stop at 23:57 WIB (another job follows). Run under one caffeinate -is.
set -u
UDID=<udid-iphone12>; TAG=ip12-e2
cd .
LAST_START=$(TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' '2026-10-27 23:15' +%s)
HARD_STOP=$(TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' '2026-10-27 23:57' +%s)
ts() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
ok=0
while (( $(date +%s) < LAST_START )); do
  echo "[$(ts)] gate check"
  python3 tools/bench/device_sweep.py --udid $UDID --repeat 1 --label $TAG-preflight --dots 2000 --bloom 1 --bench-timeout 180 >/dev/null 2>&1
  pre=$(ls -d results/bench/*-$TAG-preflight | tail -1)
  ps=$(grep -rho "thermal=[^|\"]*lowPower=[01]" $pre 2>/dev/null | head -1)
  echo "[$(ts)] power: ${ps:-none (launch failed: locked?)}"
  if [[ -n "$ps" ]]; then
    b=$(echo "$ps" | sed -n 's/.*battery=\([0-9.]*\).*/\1/p')
    if [[ "$ps" == *" unplugged "* ]]; then
      (( b >= 0.90 )) || { echo "SKIP: battery $b < 0.90"; exit 3; }
      [[ "$ps" == *"lowPower=0"* ]] || { echo "SKIP: Low Power Mode on"; exit 3; }
      ok=1; break
    fi
  fi
  sleep 30
done
(( ok )) || { echo "[$(ts)] SKIP: not unlocked+unplugged by 23:15 WIB"; exit 3; }
echo "[$(ts)] gate passed, campaign starts"
tools/bench/device_eval2.sh $UDID $TAG &
camp=$!
while kill -0 $camp 2>/dev/null; do
  if (( $(date +%s) >= HARD_STOP )); then
    echo "[$(ts)] HARD STOP 23:57: killing campaign"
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
