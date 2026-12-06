#!/bin/bash
# ParticleParty 11-29 x6p afbc repro (Main: 16:00-17:10 WIB hard end; the author's go). Orchestration only: the CC'd
# android_eval.sh / android_series.sh (part afbc) / android_eval3.py (CC-20261129-1). Diagnosis, not paper data.
# Power source: POWERBANK (Main 11-29), logged by the series' env dumps. COOL_S 15 (captures, untimed) to fit 72 launches.
#   chain6.sh SERIAL      (under one caffeinate -is, Mac on AC, full wake)
set -uo pipefail
cd .
S=${1:?serial}; TAG=x6p
END=$(TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "2026-11-29 17:02" +%s)
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
echo "[$(wib)] chain6 start; power source x6p: POWERBANK; systemstate: $(pmset -g systemstate | tr '\n' ' '); ac: $(pmset -g ac | grep -i -m1 watt)"
tools/bench/android_eval.sh "$S" install android/build-diag/ParticleParty-validation.apk || { echo "[$(wib)] diag validation install FAILED"; exit 1; }
COOL_S=15 PERFETTO=0 tools/bench/android_series.sh "$S" "$TAG" afbc "$END"; rc=$?; echo "[$(wib)] afbc exit $rc"
tools/bench/android_eval.sh "$S" stop
echo "[$(wib)] device part done"
dir=$(ls -dt results/android/series-*-"$TAG"-afbc | head -1)
n=$(( $(wc -l < "$dir/launches.csv") - 1 ))
python3 tools/bench/android_eval3.py "$TAG" --out eval3-x6p-afbc --series "$dir" --expect-scenes 0 --expect-fields "$n"; rc=$?; echo "[$(wib)] eval3 exit $rc"
