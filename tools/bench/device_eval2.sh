#!/bin/zsh
# Evaluation 2 on one iOS device: the same offscreen sweeps for every dot method, then a paced on-screen game run per
# method. Runs tools/bench/device_sweep.py once per (method, sweep); results land in results/bench/<stamp>-<tag>-*.
#
#   tools/bench/device_eval2.sh <udid> <tag>            e.g. tools/bench/device_eval2.sh <udid-iphone12> ip12-e2
#
# Needs the Release app installed on the device (README) and the device unlocked, unplugged, Low Power Mode off.
# Sweeps (3 repeats each, 1170x2532, default look):
#   flow    : dots 2k..102k, bloom on and off, methods stateless / compute / cpu (all cores) / cpu (1 thread)
#   assemble, death, boss (mandala shape): dots 20k and 80k, the three methods
#   paced   : 60 s of the game mode on screen per method (frame log)
set -u
UDID=${1:?udid}; TAG=${2:?tag}
cd "$(dirname "$0")/../.."
SWEEP="python3 tools/bench/device_sweep.py --udid $UDID --repeat 3 --size ${SIZE:-1170x2532}"   # SIZE=WxH env: offscreen size
run() { echo "[$(TZ=Asia/Jakarta date '+%H:%M:%S') WIB] $*"; eval "$SWEEP $*" || { echo "FAILED: $*"; return 1; }; }
run --label $TAG-flow-stateless --method stateless --dots 2000,5000,10000,20000,40000,80000,102400 --bloom 1,0
run --label $TAG-flow-compute   --method compute   --dots 2000,5000,10000,20000,40000,80000,102400 --bloom 1,0
run --label $TAG-flow-cpu       --method cpu       --dots 2000,5000,10000,20000,40000,80000,102400 --bloom 1,0
run --label $TAG-flow-cpu1      --method cpu --threads 1 --dots 2000,5000,10000,20000,40000,80000,102400 --bloom 1,0
for m in stateless compute cpu; do
  run --label $TAG-assemble-$m --method $m --phase assemble --dots 20000,80000
  run --label $TAG-death-$m    --method $m --phase death    --dots 20000,80000
  run --label $TAG-boss-$m     --method $m --shape mandala --tier 2 --dots 20000,80000
done
for m in stateless compute cpu; do
  run --label $TAG-paced-$m --method $m --paced 60 --repeat 1
done
echo "[$(TZ=Asia/Jakarta date '+%H:%M:%S') WIB] eval2 done"
