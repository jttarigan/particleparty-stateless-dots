#!/bin/bash
# ParticleParty 11-28 resume after the 18:0x wireless-debugging drop. One device per call, under its own caffeinate -is.
#   chain2.sh SERIAL TAG "PARTS" PERFETTO     PARTS e.g. "e1 cap" or "e2 e1t cap"
# eval3 (Mac python re-render) waits for the file $HOLD to exist (Main relays another lab job's quiet-Mac "done").
set -uo pipefail
cd .
S=$1; TAG=$2; PARTS=$3; PF=${4:-0}
HOLD=<tmp>
ep() { TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "2026-11-28 $1" +%s; }
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
echo "[$(wib)] $TAG resume chain: $PARTS (PERFETTO=$PF)"
for p in $PARTS; do
    case $p in
        e2) d=$(ep 20:15) ;; e1|e1t) d=$(ep 20:45) ;; cap) d=$(ep 21:30) ;; esac
    if [ $p = cap ]; then
        tools/bench/android_eval.sh "$S" install android/build/ParticleParty-validation.apk || { echo "[$(wib)] $TAG validation install FAILED"; exit 1; }
        PERFETTO=0 tools/bench/android_series.sh "$S" "$TAG" cap "$d"; echo "[$(wib)] $TAG cap exit $?"
    else
        PERFETTO=$PF tools/bench/android_series.sh "$S" "$TAG" $p "$d"; echo "[$(wib)] $TAG $p exit $?"
    fi
done
tools/bench/android_eval.sh "$S" stop
echo "[$(wib)] $TAG device part done; eval3 waits for $HOLD"
while [ ! -e "$HOLD" ]; do sleep 30; done
capdir=$(ls -dt results/android/series-*-"$TAG"-cap | head -1)
python3 tools/bench/android_eval3.py "$TAG" --series "$capdir"; echo "[$(wib)] $TAG eval3 exit $?"
