#!/bin/bash
# 11-29: user's final cutoff 07:10 WIB. After the running e2 series (pid $1) ends: e1t (deadline 07:03, no launch past it), then stop + uninstall.
set -uo pipefail
cd .
S=<lan-ip>; A=~/platform-tools/adb
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
while kill -0 "$1" 2>/dev/null; do sleep 10; done
d=$(ls -dt results/android/series-*-a56-e2 | head -1); echo "[$(wib)] e2 ended: $(grep 'e2 done' $d/run.log | tail -1)"
PERFETTO=0 tools/bench/android_series.sh "$S" a56 e1t 1795910598; echo "[$(wib)] e1t exit $?"
tools/bench/android_eval.sh "$S" stop
echo "pidof: '$($A -s $S shell pidof com.josta.particleparty | tr -d '\r')'"
$A -s $S uninstall com.josta.particleparty
echo "[$(wib)] pm -3 hits: $($A -s $S shell pm list packages -3 | grep -c particleparty)"
