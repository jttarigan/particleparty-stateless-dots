#!/bin/bash
# ParticleParty 11-29 morning a56 slot (05:40-07:50 WIB): owed e2 + e1t + cap. Orchestration only
# (same as chain2.sh with tonight's deadlines; eval3 runs right away, no quiet Mac booked).
#   chain3.sh SERIAL TAG "PARTS" PERFETTO
set -uo pipefail
cd .
S=$1; TAG=$2; PARTS=$3; PF=${4:-0}
ep() { TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "2026-11-29 $1" +%s; }
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
echo "[$(wib)] $TAG evening chain: $PARTS (PERFETTO=$PF); systemstate: $(pmset -g systemstate | tr '\n' ' ')"
for p in $PARTS; do
    case $p in
        e2) d=$(ep 06:55) ;; e1|e1t) d=$(ep 07:15) ;; cap) d=$(ep 07:50) ;; esac
    if [ $p = cap ]; then
        tools/bench/android_eval.sh "$S" install android/build/ParticleParty-validation.apk || { echo "[$(wib)] $TAG validation install FAILED"; exit 1; }
        PERFETTO=0 tools/bench/android_series.sh "$S" "$TAG" cap "$d"; echo "[$(wib)] $TAG cap exit $?"
    else
        PERFETTO=$PF tools/bench/android_series.sh "$S" "$TAG" $p "$d"; echo "[$(wib)] $TAG $p exit $?"
    fi
done
tools/bench/android_eval.sh "$S" stop
echo "[$(wib)] $TAG device part done"
capdir=$(ls -dt results/android/series-*-"$TAG"-cap | head -1)
python3 tools/bench/android_eval3.py "$TAG" --series "$capdir"; echo "[$(wib)] $TAG eval3 exit $?"
