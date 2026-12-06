#!/bin/bash
# ParticleParty 11-28 day session: x6p + a56 in parallel. Started under one `caffeinate -is`.
set -uo pipefail
cd .
ADB=$HOME/platform-tools/adb
X=adb-<serial>._adb-tls-connect._tcp
S=adb-<serial>._adb-tls-connect._tcp
ep() { TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "2026-11-28 $1" +%s; }
D_E2=$(ep 19:30); D_E1=$(ep 20:35); D_CAP=$(ep 21:30)
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }

chain() {  # SERIAL TAG E1PART [PERFETTO]
    local s=$1 tag=$2 e1=$3 pf=${4:-0}
    echo "[$(wib)] $tag chain start (PERFETTO=$pf)"
    PERFETTO=$pf tools/bench/android_series.sh "$s" "$tag" e2 "$D_E2"; echo "[$(wib)] $tag e2 exit $?"
    PERFETTO=$pf tools/bench/android_series.sh "$s" "$tag" "$e1" "$D_E1"; echo "[$(wib)] $tag $e1 exit $?"
    tools/bench/android_eval.sh "$s" install android/build/ParticleParty-validation.apk || { echo "[$(wib)] $tag validation install FAILED"; return 1; }
    tools/bench/android_series.sh "$s" "$tag" cap "$D_CAP"; echo "[$(wib)] $tag cap exit $?"
    local capdir; capdir=$(ls -dt results/android/series-*-"$tag"-cap | head -1)
    python3 tools/bench/android_eval3.py "$tag" --series "$capdir"; echo "[$(wib)] $tag eval3 exit $?"
    tools/bench/android_eval.sh "$s" stop; echo "[$(wib)] $tag chain end"
}

# a56: wait (max 60 min) for the charger before its series
a56() {
    for i in $(seq 1 120); do
        b=$($ADB -s $S shell dumpsys battery 2>/dev/null | tr -d '\r')
        grep -qE '(AC|USB) powered: true' <<< "$b" && { echo "[$(wib)] a56 on charger"; chain $S a56 e1t 0; return; }
        [ $i = 1 ] && echo "[$(wib)] a56 waits for the charger"
        sleep 30
    done
    echo "[$(wib)] a56: no charger after 60 min, a56 part NOT run"
}

chain $X x6p e1 1 > results/android/chain-20261128-x6p.log 2>&1 &
a56 > results/android/chain-20261128-a56.log 2>&1 &
wait
echo "[$(wib)] both chains finished"
