#!/bin/bash
# ParticleParty 11-29 afternoon a56 slot (Main: 15:00-17:00 WIB; the author's go). Orchestration only: the CC'd
# android_eval.sh / android_series.sh / android_eval3.py do the work (CC-20261129-1; APKs = CC-20261128-2 build).
#   chain5.sh SERIAL      (under one caffeinate -is, Mac on AC, full wake)
# 1. timing APK; the one failed e2 launch of 11-29 (a56-death-compute-r0, same args, seed 101) with the series gates
#    (a 1-launch call of the gate is not exposed, so: battery/charger/thermal checked here, the rest by android_eval.sh)
# 2. validation APK; cap series (6 scenes + 27 fields); eval3.  Uninstall is done by hand after the pull is checked.
set -uo pipefail
cd .
S=${1:?serial}; TAG=a56; ADB=$HOME/platform-tools/adb
END=$(TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "2026-11-29 16:55" +%s)
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
echo "[$(wib)] chain5 start; systemstate: $(pmset -g systemstate | tr '\n' ' '); ac: $(pmset -g ac | grep -i -m1 watt)"
tools/bench/android_eval.sh "$S" install android/build/ParticleParty.apk || { echo "[$(wib)] timing install FAILED"; exit 1; }
bat=$($ADB -s "$S" shell dumpsys battery | tr -d '\r'); ts=$($ADB -s "$S" shell dumpsys thermalservice | tr -d '\r' | awk -F': ' '/^Thermal Status:/{print $2}' | head -1)
lvl=$(awk -F': ' '/^ *level:/{print $2; exit}' <<< "$bat")
echo "pre-gate: level ${lvl:-?} %, thermal ${ts:-?}, $(grep -E 'powered: true' <<< "$bat" | tr '\n' ' ')"
# CC-20261129-1 F3: the timed launch also needs the timing APK installed (md5) and no lock screen
got=$(tools/bench/android_eval.sh "$S" apkmd5 2>/dev/null | tr -d '\r'); want=$(md5 -q android/build/ParticleParty.apk)
kg=$($ADB -s "$S" shell dumpsys window 2>/dev/null | grep -A2 "KeyguardStateMonitor" | grep -o "mIsShowing=[a-z]*" | head -1)
echo "pre-gate: apk ${got:-unreadable} (want $want), keyguard ${kg:-unreadable}"
if [ "$got" = "$want" ] && [ "$kg" = "mIsShowing=false" ] && \
   grep -qE "(AC|USB|Wireless|Dock) powered: true" <<< "$bat" && [ -n "$lvl" ] && [ "$lvl" -ge 40 ] && [ -n "$ts" ] && [ "$ts" -le 1 ]; then
    TIMEOUT_S=390 tools/bench/android_eval.sh "$S" bench "$TAG-death-compute-r0" --method compute --phase death --dots 20000,80000 --repeat 1 --shuffle 101 --cooldown-ms 2000; rc=$?
    echo "[$(wib)] e2 relaunch exit $rc"
else echo "[$(wib)] e2 relaunch GATED (not run)"; fi
sleep 30
tools/bench/android_eval.sh "$S" install android/build/ParticleParty-validation.apk || { echo "[$(wib)] validation install FAILED"; exit 1; }
PERFETTO=0 tools/bench/android_series.sh "$S" "$TAG" cap "$END"; rc=$?; echo "[$(wib)] cap exit $rc"
tools/bench/android_eval.sh "$S" stop
echo "[$(wib)] device part done"
capdir=$(ls -dt results/android/series-*-"$TAG"-cap | head -1)
python3 tools/bench/android_eval3.py "$TAG" --series "$capdir"; rc=$?; echo "[$(wib)] eval3 exit $rc"
