#!/bin/zsh
# Evaluation 2 on the Mac: the same offscreen sweeps as device_eval2.sh (no paced on-screen run), Release build, with
# the lab's Mac-measured preconditions enforced (sweep.py --strict) and a powermetrics capture for the effective CPU
# clock when Main's root waiter runs. Results land in results/bench/<stamp>-<tag>-*; the run log, the per-sweep epoch
# windows (to slice powermetrics) and the plist go to results/bench/<stamp>-<tag>-power/.
#
#   caffeinate -is tools/bench/mac_eval2.sh m5-e2        (inside a quiet-Mac slot booked with Main; build Release first)
set -u
TAG=${1:?tag}
cd "$(dirname "$0")/../.."
PWR=results/bench/$(date -u +%Y%m%dT%H%M%SZ)-$TAG-power
mkdir -p "$PWR"
LOG=$PWR/run.log; WIN=$PWR/windows.csv
TRIG=/tmp/labpm_go/particleparty; PLIST=/var/tmp/labpm/particleparty.plist
exec > >(tee -a "$LOG") 2>&1
APP=build/dd/Build/Products/Release/ParticleParty.app/Contents/MacOS/ParticleParty
[ -x "$APP" ] || { echo "no Release binary at $APP: refusing (build Release first)"; exit 1; }
. tools/bench/mac_gates.sh
precheck || { echo "precheck failed: refusing to start (powermetrics not triggered)"; exit 1; }
echo "binary md5 $(md5 -q $APP); git $(git rev-parse --short HEAD)$(git diff --quiet HEAD -- . || echo ' (dirty)')"

TRIG_T=""
if pgrep -U 0 -f labpm_go >/dev/null; then
  [ -e "$PLIST" ] && echo "note: $PLIST exists before the trigger (older capture)"
  touch "$TRIG" || { echo "cannot touch $TRIG: refusing"; exit 1; }
  TRIG_T=$(date +%s); CAP_END=$((TRIG_T + 1500)); echo "powermetrics triggered $TRIG_T via $TRIG (fixed 25 min; sweeps ending after $CAP_END are logged ok-nopm)"
  sleep 3     # let powermetrics start before the first window
else
  echo "no root waiter: running without powermetrics (effective clock not recorded)"
fi

echo "label,start_epoch,end_epoch,status" > "$WIN"
SWEEP="python3 tools/bench/sweep.py --strict --repeat 3 --app $APP"
DOTS=2000,5000,10000,20000,40000,80000,102400
run --label $TAG-flow-stateless --method stateless --dots $DOTS --bloom 1,0
run --label $TAG-flow-compute   --method compute   --dots $DOTS --bloom 1,0
run --label $TAG-flow-cpu       --method cpu       --dots $DOTS --bloom 1,0
run --label $TAG-flow-cpu1      --method cpu --threads 1 --dots $DOTS --bloom 1,0
for m in stateless compute cpu; do
  run --label $TAG-assemble-$m --method $m --phase assemble --dots 20000,80000
  run --label $TAG-death-$m    --method $m --phase death    --dots 20000,80000
  run --label $TAG-boss-$m     --method $m --shape mandala --tier 2 --dots 20000,80000
done
echo "[$(TZ=Asia/Jakarta date '+%H:%M:%S') WIB] mac eval2 sweeps done; powermetrics (if any) runs on to its fixed end (25 min after the trigger)"
# The waiter's capture is fixed in length (25 min, 10-25): send Main "done" now, copy the plist after its end.
[ -n "$TRIG_T" ] && echo "after $(TZ=Asia/Jakarta date -r $((TRIG_T + 1530)) '+%H:%M') WIB: [ \$(stat -f %m $PLIST) -ge $TRIG_T ] && cp $PLIST $PWR/powermetrics.plist || echo 'plist older than this trigger: not ours'"
echo "sweeps not ok (refused, failed or skipped): $NBAD"; [ $NBAD = 0 ]
