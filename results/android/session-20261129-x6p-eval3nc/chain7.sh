#!/bin/bash
# ParticleParty 11-29 evening x6p eval 3 rerun with compression OFF (Main: 20:00-21:00 WIB hard end, after another lab job's
# "done x6p"; the author's go 16:5x). Orchestration only: CC'd android_series.sh part cap with CAP_COMPRESSION=off on the
# diagnostic validation APK (android/build-diag) + android_eval3.py (CC-20261129-1 + delta CC-20261129-2).
# The x6p comes off another lab job's unplugged battery runs: wait (to 20:20) until it is on a charger, >= 40 % and thermal <= 1.
#   chain7.sh SERIAL "POWER SOURCE"      (under one caffeinate -is, Mac on AC, full wake)
set -uo pipefail
cd . || exit 1
S=${1:?serial}; SRC=${2:?power source (powerbank|wall)}; TAG=x6p; ADB=$HOME/platform-tools/adb
ep() { TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M:%S' "2026-11-29 $1:00" +%s; }
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
START=$(ep ${START_HM:-20:00}); WAIT_END=$(ep ${WAIT_HM:-20:18}); END=$(ep 20:55)   # END: no launch whose estimate passes 20:55 (hard end 21:00)
echo "[$(wib)] chain7 start; x6p power source: $SRC; systemstate: $(pmset -g systemstate | tr '\n' ' '); ac: $(pmset -g ac | grep -i -m1 watt)"
while [ "$(date +%s)" -lt "$START" ]; do sleep 10; done
echo "stay_on_while_plugged_in=$($ADB -s "$S" shell settings get global stay_on_while_plugged_in 2>/dev/null | tr -d '\r') (android_series.sh refuses without Stay awake)"
while :; do
    bat=$($ADB -s "$S" shell dumpsys battery 2>/dev/null | tr -d '\r'); lvl=$(awk -F': ' '/^ *level:/{print $2; exit}' <<< "$bat")
    ts=$($ADB -s "$S" shell dumpsys thermalservice 2>/dev/null | tr -d '\r' | awk -F': ' '/^Thermal Status:/{print $2}' | head -1)
    chg=0; grep -qE "(AC|USB|Wireless|Dock) powered: true" <<< "$bat" && chg=1
    src=$(grep -oE "(AC|USB|Wireless|Dock) powered: true" <<< "$bat" | head -1)
    pw=$($ADB -s "$S" shell dumpsys power 2>/dev/null | tr -d '\r'); awake=0; grep -q "mWakefulness=Awake" <<< "$pw" && awake=1
    kg=$($ADB -s "$S" shell dumpsys window 2>/dev/null | grep -A2 "KeyguardStateMonitor" | grep -o "mIsShowing=[a-z]*" | head -1)
    pid=$($ADB -s "$S" shell "pidof com.josta.particleparty; echo rc=\$?" 2>/dev/null | tr -d '\r'); idle=0; grep -q "rc=1" <<< "$pid" && idle=1
    echo "[$(wib)] pre-wait: charging $chg (${src:-none}), level ${lvl:-?} %, thermal ${ts:-?}, awake $awake, ${kg:-keyguard unreadable}, app idle $idle"
    [ $chg = 1 ] && [ -n "$lvl" ] && [ "$lvl" -ge 40 ] && [ -n "$ts" ] && [ "$ts" -le 1 ] && [ $awake = 1 ] && [ "$kg" = "mIsShowing=false" ] && [ $idle = 1 ] && break
    [ "$(date +%s)" -ge "$WAIT_END" ] && { echo "[$(wib)] x6p not ready by ${WAIT_HM:-20:18}: NOT run"; exit 1; }
    sleep 60
done
got=$(tools/bench/android_eval.sh "$S" apkmd5 2>/dev/null | tr -d '\r')
[ "$got" = "$(md5 -q android/build-diag/ParticleParty-validation.apk)" ] || \
    { tools/bench/android_eval.sh "$S" install android/build-diag/ParticleParty-validation.apk || { echo "[$(wib)] diag install FAILED"; exit 1; }; }
T0=$(date -u +%Y%m%dT%H%M%SZ)
APK_DIR=android/build-diag CAP_COMPRESSION=off PERFETTO=0 tools/bench/android_series.sh "$S" "$TAG" cap "$END"; cap_rc=$?
echo "[$(wib)] cap (compression off) exit $cap_rc"
tools/bench/android_eval.sh "$S" stop
echo "[$(wib)] device part done"
# this run's series folder: newest by its UTC name, and not older than this chain's start (CC-20261129-2 F2)
dir=$(ls -d results/android/series-*-"$TAG"-cap | sort | tail -1)
name=$(basename "$dir"); stamp=${name#series-}; stamp=${stamp%%-*}
[[ "$stamp" > "$T0" || "$stamp" == "$T0" ]] || { echo "[$(wib)] no series folder from this run (newest $name): eval3 not run"; exit 1; }
# eval3 runs on an incomplete series too (it reports what is missing and fails); the chain's exit says whether all passed
python3 tools/bench/android_eval3.py "$TAG" --out eval3-x6p-nocomp --series "$dir"; eval_rc=$?
echo "[$(wib)] eval3 exit $eval_rc"
[ $cap_rc -eq 0 ] && [ $eval_rc -eq 0 ]
