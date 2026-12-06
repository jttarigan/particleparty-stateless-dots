#!/bin/zsh
# Evaluation 1 on the Mac, quiet: the dot-size x resolution x bloom flow grid and the entity split, stateless, Release,
# the same grid as the iOS devices (dots up to 102400), with the lab's Mac-measured preconditions enforced
# (sweep.py --strict). Replaces the 10-22 development sweep (busy Mac). Phases, death and boss are already quiet
# (mac_eval2.sh, 10-25). Results land in results/bench/<stamp>-<tag>-*; the run log and per-sweep epoch windows go to
# results/bench/<stamp>-<tag>-power/. About 8 min.
#
#   caffeinate -is tools/bench/mac_eval1.sh m5-e1        (inside a quiet-Mac slot booked with Main; build Release first)
set -u
TAG=${1:?tag}
cd "$(dirname "$0")/../.."
PWR=results/bench/$(date -u +%Y%m%dT%H%M%SZ)-$TAG-power
mkdir -p "$PWR"
LOG=$PWR/run.log; WIN=$PWR/windows.csv
exec > >(tee -a "$LOG") 2>&1
APP=build/dd/Build/Products/Release/ParticleParty.app/Contents/MacOS/ParticleParty
[ -x "$APP" ] || { echo "no Release binary at $APP: refusing (build Release first)"; exit 1; }
. tools/bench/mac_gates.sh
precheck || { echo "precheck failed: refusing to start"; exit 1; }
echo "binary md5 $(md5 -q $APP); git $(git rev-parse --short HEAD)$(git diff --quiet HEAD -- . || echo ' (dirty)')"
pmset -g ac | grep -v -i serial
echo "xcode now: $(xcodebuild -version | tr '\n' ' ')(binary built 10-30 with Xcode 27.1; no rebuild in this script)"

echo "label,start_epoch,end_epoch,status" > "$WIN"
SWEEP="python3 tools/bench/sweep.py --strict --repeat 3 --app $APP"
run --label $TAG-flow --method stateless --dots 2000,5000,10000,20000,40000,80000,102400 \
    --dot-size 0.02,0.034,0.06 --res 0.5,1 --bloom 1,0
run --label $TAG-entities --method stateless --entities 40,100,400,1000 --dots 40000
echo "[$(TZ=Asia/Jakarta date '+%H:%M:%S') WIB] mac eval1 sweeps done"
echo "sweeps not ok (refused, failed or skipped): $NBAD"; [ $NBAD = 0 ]
