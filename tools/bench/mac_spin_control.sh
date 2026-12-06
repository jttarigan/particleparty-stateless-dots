#!/bin/zsh
# GPU-idle control on the Mac (paper section 6.4): does the GPU's measured frame time grow because it idles between
# frames, and does its clock/residency show why? Same offscreen flow sweep (stateless, rings, dot size 0.034, bloom on)
# with a CPU busy-wait of 0 / 1000 / 2500 / 4500 us before every frame, plus the cpu method on 1 thread and on all
# cores, in two interleaved rounds, under a powermetrics capture (gpu_power,cpu_power at 100 ms) from Main's root waiter.
# Per-sweep epoch windows go to windows.csv for slicing the plist. Release binary only, no rebuild (md5 checked).
#
#   caffeinate -is tools/bench/mac_spin_control.sh m5-spin     (only inside a quiet slot, after Main's "go PP")
set -u
TAG=${1:?tag}
cd "$(dirname "$0")/../.."
APP=build/dd/Build/Products/Release/ParticleParty.app/Contents/MacOS/ParticleParty
MD5=d904415b
PWR=results/bench/$(date -u +%Y%m%dT%H%M%SZ)-$TAG-power
mkdir -p "$PWR"
LOG=$PWR/run.log; WIN=$PWR/windows.csv
TRIG=/tmp/labpm_go/particleparty; PLIST=/var/tmp/labpm/particleparty.plist
exec > >(tee -a "$LOG") 2>&1
[ "$(md5 -q $APP | cut -c1-8)" = $MD5 ] || { echo "Release binary md5 is not $MD5: refusing"; exit 1; }
. tools/bench/mac_gates.sh
precheck || { echo "precheck failed: refusing to start (powermetrics not triggered)"; exit 1; }
echo "binary md5 $MD5 (Release, built 10-30 with Xcode 27.1); xcode now: $(xcodebuild -version 2>/dev/null | head -1)"

TRIG_T=""
if pgrep -U 0 -f labpm_go >/dev/null; then
  [ -e "$PLIST" ] && echo "note: $PLIST exists before the trigger (older capture)"
  touch "$TRIG" || { echo "cannot touch $TRIG: refusing"; exit 1; }
  TRIG_T=$(date +%s); CAP_END=$((TRIG_T + 900)); CAP_ABORT=1
  echo "powermetrics triggered $TRIG_T via $TRIG (15 min fixed; no sweep starts after $CAP_END)"
  sleep 3
else
  echo "no root waiter: refusing (this control exists for the GPU clock/residency capture)"; exit 1
fi

echo "label,start_epoch,end_epoch,status" > "$WIN"
SWEEP="python3 tools/bench/sweep.py --strict --repeat 3 --app $APP --bloom 1"
DOTS=20000,40000,80000,102400
for r in 1 2; do
  for s in 0 1000 2500 4500; do
    run --label $TAG-r$r-spin$s --method stateless --cpu-spin-us $s --dots $DOTS
  done
  run --label $TAG-r$r-cpu  --method cpu --dots $DOTS
  run --label $TAG-r$r-cpu1 --method cpu --threads 1 --dots $DOTS
done
echo "[$(TZ=Asia/Jakarta date '+%H:%M:%S') WIB] spin control done: send Main \"done PP\" now"
[ -n "$TRIG_T" ] && echo "after $(TZ=Asia/Jakarta date -r $((TRIG_T + 905)) '+%H:%M') WIB: [ \$(stat -f %m $PLIST) -ge $TRIG_T ] && cp $PLIST $PWR/powermetrics.plist || echo 'plist older than this trigger: not ours'"
echo "sweeps not ok (refused, failed or skipped): $NBAD"; [ $NBAD = 0 ]
