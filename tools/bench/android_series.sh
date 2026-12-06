#!/bin/bash
# android_series.sh — one device's Android evaluation series, driven from the Mac over adb (plan: docs/cc/plan_android_20261128.md).
# Every sweep is its own app launch through android_eval.sh (own folder on the phone, pulled right after the launch,
# judged by its status.txt), so a lost connection costs at most the launch in progress.
#
#   tools/bench/android_series.sh SERIAL TAG PART [DEADLINE_EPOCH]
#     PART  e2    eval 2: flow (dots 2k..102k, bloom 1/0) per method stateless/compute/cpu/cpu1 + assemble/death/boss
#                 (20k, 80k) per method; 3 process repeats, the method order rotated per repeat (counterbalanced)
#           e1    eval 1: stateless flow grid (dots 2k..102k x dot size 0.02/0.034/0.06 x res 0.5/1 x bloom 1/0) + the
#                 entity split (40..1000 entities, 40k dots); 3 process repeats
#           e1t   eval 1 lite (borrowed devices): dots 2001,5000,10000,20001 x the 3 dot sizes, res 1, bloom 1; 3 repeats
#           cap   eval 3 captures (VALIDATION APK): scenes grid/boss per method with --validate, then the field set
#                 (9 shapes x 32/128/512 dots, dot size 0.034, seed 1, tick 240) for score.py
#                 CAP_COMPRESSION=off|default (env): every cap launch also gets --compression X (diagnostic APK only)
#           afbc  eval 3 repro (x6p tile corruption 11-28; validation APK): the 9 fields
#                 diamond/cross/dart x 32/128/512 dots in 3 rounds; per round and field the arms orig (--validate, as 11-28)
#                 and nocomp (+ --compression off) in rotated order; round 0 adds comp (+ --compression default: reports
#                 the driver's compression per target) and sync (+ --sync-validate). Not data for the paper: diagnosis only.
#           cpuck CPU-baseline check (RE round 2, R2-06): method cpu, flow ring, bloom 1, dots 2k/10k/40k/102k, arms
#                 map1 (1 thread, state in the mapped buffer = the evaluation 2 baseline), heap1 (1 thread, heap state +
#                 copy into the mapped buffer), pin1 / heappin1 (as map1 / heap1 with the thread pinned to CPU $BIG_CPU),
#                 map8 / heap8 (all cores); 3 process repeats, arm order rotated. Needs BIG_CPU (env: the fastest core)
#           cpuck2 follow-up: arms map1, heapall1 (1 thread), heapall8 (all cores); heapall = cpuHeap 2 (state, records
#                 and ranges in heap memory); 3 repeats, rotated
#           nck   x6p compression check (RE round 2 N1): ring flow, dots 2k..102k, bloom 1/0, methods stateless /
#                 compute / cpu (all cores), arms def (no flag = the evaluation 2 path) and off (--compression off);
#                 3 process repeats; per repeat the arm order alternates and the methods rotate. Start at full charge
#                 after a rest (MIN_BATT=95 recommended)
#     DEADLINE_EPOCH  absolute end (epoch s): no launch starts when its estimate would pass it; default now + 4 h
# Gates before every launch (refuse = stop the series, no retry): adb state "device"; screen awake; on a charger;
# battery >= MIN_BATT (default 40); thermal status <= 1 (waits up to 5 min for it to fall); nothing of ours running.
# Env: COOL_S (default 30) idle seconds between launches; SHUFFLE_COOL_MS (default 2000) --cooldown-ms inside a launch.
# Log: results/android/series-<UTC stamp>-<TAG>-<PART>/run.log and launches.csv (label, runid, start, end, status; one row
# per planned launch, skipped ones included). Exit 0 only when every planned launch is ok.
# Refuses to start unless the installed APK is the right one for PART (md5) and the screen stays on between launches.
set -uo pipefail
ADB=${ADB:-$HOME/platform-tools/adb}
SERIAL=${1:?serial}; TAG=${2:?tag}; PART=${3:?part}
DEADLINE=${4:-$(( $(date +%s) + 4 * 3600 ))}
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
EVAL=$ROOT/tools/bench/android_eval.sh
PKG=com.josta.particleparty
[ "$PART" = nck ] && MIN_BATT=${MIN_BATT:-95}   # CC-20261202-1 F1: N1 tests the full-charge condition
COOL_S=${COOL_S:-30}; MIN_BATT=${MIN_BATT:-40}; SHUFFLE_COOL_MS=${SHUFFLE_COOL_MS:-2000}
SER=$ROOT/results/android/series-$(date -u +%Y%m%dT%H%M%SZ)-$TAG-$PART
mkdir -p "$SER"
LOG=$SER/run.log; LAUNCHES=$SER/launches.csv
exec > >(tee -a "$LOG") 2>&1
echo "label,runid,start_epoch,end_epoch,status" > "$LAUNCHES"
A() { "$ADB" -s "$SERIAL" "$@"; }
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
cleanup() { "$EVAL" "$SERIAL" stop >/dev/null 2>&1 || echo "WARNING: final stop failed (check the device by hand)"; echo "[$(wib)] series end ($PART)"; }
trap cleanup EXIT
trap 'echo "[$(wib)] interrupted"; echo "${CUR_LABEL:-none},,$(date +%s),$(date +%s),interrupted" >> "$LAUNCHES"; exit 130' INT TERM
echo "runner nice $(ps -o nice= -p $$ | tr -d ' ') (Mac side; the timings are taken on the phone)"
echo "[$(wib)] series $TAG $PART on serial-<redacted>, deadline $(TZ=Asia/Jakarta date -r "$DEADLINE" '+%Y-%m-%d %H:%M WIB') ($DEADLINE)"

# --- series preconditions (refuse to start)
# the right APK: timing and validation APKs share package and version; a timed part must never run on the
# (debuggable, validation-layer) validation APK, and cap needs the validation APK
# APK_DIR: where the expected APK lives (default android/build: since CC-20261201 one build has every flag, the
# diagnostic android/build-diag of 11-29 is history; F1)
CAP_COMPRESSION=${CAP_COMPRESSION:-}
APK_DIR=${APK_DIR:-$ROOT/android/build}
APK_DIR=$(cd "$APK_DIR" 2>/dev/null && pwd) || { echo "REFUSED: APK_DIR not found"; exit 2; }
case $PART in cap|afbc) WANT_APK=$APK_DIR/ParticleParty-validation.apk;; *) WANT_APK=$APK_DIR/ParticleParty.apk;; esac
echo "apk dir: $APK_DIR"
# the app refuses unknown flags since CC-20261201 and eval3 checks every sidecar's compression report
case "$CAP_COMPRESSION" in ""|off|default) ;; *) echo "REFUSED: CAP_COMPRESSION must be off or default"; exit 2;; esac
[ -n "$CAP_COMPRESSION" ] && [ $PART != cap ] && { echo "REFUSED: CAP_COMPRESSION only for part cap"; exit 2; }
CAPX=""; [ -n "$CAP_COMPRESSION" ] && CAPX="--compression $CAP_COMPRESSION"
# CC-20261201-6 F1: refuse an APK older than the native sources it is built from
if [ -n "$(find "$ROOT/android/src" "$ROOT/core" "$ROOT/android/shaders" -type f -newer "$WANT_APK" 2>/dev/null | head -1)" ]; then
    echo "REFUSED: sources are newer than $(basename "$WANT_APK") (rebuild with android/build.sh and install)"; exit 2; fi
WANT=$(md5 -q "$WANT_APK" 2>/dev/null); GOT=$("$EVAL" "$SERIAL" apkmd5 2>/dev/null | tr -d '\r')
echo "apk: want $(basename "$WANT_APK") $WANT, installed ${GOT:-unreadable}"
[ -n "$WANT" ] && [ "$GOT" = "$WANT" ] || { echo "REFUSED: installed APK is not $(basename "$WANT_APK") (android_eval.sh SERIAL install <apk>)"; exit 2; }
# the screen must stay on between launches (the app is stopped then, so its keep-screen-on does not hold)
STAYON=$(A shell settings get global stay_on_while_plugged_in 2>/dev/null | tr -d '\r'); SOT=$(A shell settings get system screen_off_timeout 2>/dev/null | tr -d '\r')
echo "screen: stay_on_while_plugged_in=${STAYON:-?} screen_off_timeout=${SOT:-?} ms"
if ! { [ -n "$STAYON" ] && [ "$STAYON" != 0 ] && [ "$STAYON" != null ]; } && ! { [ -n "$SOT" ] && [ "$SOT" -ge 600000 ] 2>/dev/null; }; then
    echo "REFUSED: neither Stay awake nor a screen timeout >= 10 min (Developer options -> Stay awake)"; exit 2; fi
SOT_LONG=0; [ -n "$SOT" ] && [ "$SOT" -ge 600000 ] 2>/dev/null && SOT_LONG=1
case "$STAYON" in ""|null|*[!0-9]*) STAYON=0;; esac
KG_KNOWN=1
[ "$PART" = nck ] && [ "$MIN_BATT" -lt 95 ] && { echo "REFUSED: nck needs MIN_BATT >= 95"; exit 2; }
# CC-20261202-1 F6: HOME in front (a slow-resuming app under ours made launches miss 'resumed on top', 12-01), Mac load logged
A shell am start -a android.intent.action.MAIN -c android.intent.category.HOME >/dev/null 2>&1 || echo "note: HOME start failed"
echo "mac load: $(sysctl -n vm.loadavg)"; echo "other lab apps: $(A shell pm list packages -3 2>/dev/null | tr -d '\r' | grep -c josta) josta packages installed"
A shell pidof traced_probes >/dev/null 2>&1 && echo "note: traced_probes running (Perfetto)"

gate() {   # 0 = ok to launch; 1 = stop the series
    [ "$(A get-state 2>/dev/null | tr -d '\r')" = device ] || { echo "GATE: adb not connected"; return 1; }
    local pw; pw=$(A shell dumpsys power 2>/dev/null) || { echo "GATE: power state unreadable"; return 1; }
    grep -q "mWakefulness=Awake" <<< "$pw" || { echo "GATE: screen not awake"; return 1; }   # no `adb | grep -q` (SIGPIPE under pipefail)
    local win; win=$(A shell dumpsys window 2>/dev/null) || { echo "GATE: window state unreadable"; return 1; }
    local kg; kg=$(grep -A2 "KeyguardStateMonitor" <<< "$win" | grep -o "mIsShowing=[a-z]*" | head -1)
    if [ -z "$kg" ]; then [ $KG_KNOWN = 1 ] && echo "note: keyguard state not reported by this OS (not gated)"; KG_KNOWN=0
    elif [ "$kg" != "mIsShowing=false" ]; then echo "GATE: lock screen showing ($kg)"; return 1; fi
    local pid; pid=$(A shell "pidof $PKG; echo rc=\$?" 2>/dev/null | tr -d '\r') || { echo "GATE: process list unreadable"; return 1; }
    grep -q "rc=" <<< "$pid" || { echo "GATE: process list unreadable"; return 1; }
    [ -n "$(grep -v 'rc=' <<< "$pid")" ] && { echo "GATE: $PKG still running"; return 1; }
    local bat; bat=$(A shell dumpsys battery | tr -d '\r') || { echo "GATE: battery unreadable"; return 1; }
    grep -qE "(AC|USB|Wireless|Dock) powered: true" <<< "$bat" || { echo "GATE: not on a charger"; return 1; }   # no pipe into grep -q (F3)
    # Stay awake is a bitmask of charger types (1 AC, 2 USB, 4 wireless, 8 dock): it must cover the charger in use (F10)
    if [ $SOT_LONG = 0 ]; then
        local bits=0
        grep -q "AC powered: true" <<< "$bat" && bits=$((bits | 1)); grep -q "USB powered: true" <<< "$bat" && bits=$((bits | 2))
        grep -q "Wireless powered: true" <<< "$bat" && bits=$((bits | 4)); grep -q "Dock powered: true" <<< "$bat" && bits=$((bits | 8))
        [ $(( STAYON & bits )) -ne 0 ] 2>/dev/null || { echo "GATE: Stay awake ($STAYON) does not cover this charger ($bits)"; return 1; }
    fi
    # the right APK before every launch, not only at the start (F4)
    [ "$("$EVAL" "$SERIAL" apkmd5 2>/dev/null | tr -d '\r')" = "$WANT" ] || { echo "GATE: installed APK is not $(basename "$WANT_APK")"; return 1; }
    local lvl; lvl=$(awk -F': ' '/^ *level:/{print $2; exit}' <<< "$bat")
    [ -n "$lvl" ] && [ "$lvl" -ge "$MIN_BATT" ] || { echo "GATE: battery ${lvl:-unreadable} % < $MIN_BATT"; return 1; }
    local n=0 ts
    while :; do
        ts=$(A shell dumpsys thermalservice 2>/dev/null | tr -d '\r' | awk -F': ' '/^Thermal Status:/{print $2}' | head -1)
        [ -n "$ts" ] || { echo "GATE: thermal status unreadable"; return 1; }
        [ "$ts" -le 1 ] && break
        n=$((n + 1)); [ $n -gt 30 ] && { echo "GATE: thermal status $ts for 5 min"; return 1; }
        sleep 10
    done
    echo "gate ok: battery $lvl %, thermal $ts"
}

# run LABEL EST_S KIND ARGS...   (KIND bench|capture). Every planned launch gets a row in launches.csv, also the
# ones skipped (deadline, gate, earlier stop), so the analysis can see what is missing.
STOPPED=0; CONSEC_FAIL=0; CUR_LABEL=""
run() {
    local label=$1 est=$2 kind=$3; shift 3
    local now; now=$(date +%s)
    if [ $STOPPED = 1 ]; then echo "$label,,$now,$now,skipped" >> "$LAUNCHES"; return 1; fi
    if [ $(( now + est )) -gt "$DEADLINE" ]; then echo "[$(wib)] deadline: skip $label and the rest"; STOPPED=1; echo "$label,,$now,$now,deadline" >> "$LAUNCHES"; return 1; fi
    gate || { STOPPED=1; echo "[$(wib)] series stopped before $label"; echo "$label,,$now,$(date +%s),gate" >> "$LAUNCHES"; return 1; }
    now=$(date +%s)   # the gate may have waited for the thermal status (CC-20261129-2 F5)
    if [ $(( now + est )) -gt "$DEADLINE" ]; then echo "[$(wib)] deadline (after gate): skip $label and the rest"; STOPPED=1; echo "$label,,$now,$now,deadline" >> "$LAUNCHES"; return 1; fi
    local t0; t0=$(date +%s); CUR_LABEL=$label
    echo "[$(wib)] $kind $label: $*"
    local st=ok
    # launch timeout: 3x the estimate + 2 min, but never more than 10 min past the deadline
    local to=$(( est * 3 + 120 )); local cap=$(( DEADLINE - t0 + 600 )); [ $to -gt $cap ] && to=$cap
    # Mac-side watchdog: a stalled wireless adb call must not hang past the launch timeout (F6); the next gate then
    # finds the app still running and stops the series, and cleanup() stops the app
    local outp; outp=$(TIMEOUT_S=$to perl -e 'alarm shift; exec @ARGV or exit 127' $(( to + 240 )) "$EVAL" "$SERIAL" "$kind" "$label" "$@" 2>&1) || st=FAILED
    echo "$outp" | grep -v "^launch "
    local runid; runid=$(grep -oE "^[0-9]{8}T[0-9]{6}Z-$label" <<< "$outp" | tail -1)
    echo "$label,$runid,$t0,$(date +%s),$st" >> "$LAUNCHES"; CUR_LABEL=""
    if [ $st = FAILED ]; then
        CONSEC_FAIL=$((CONSEC_FAIL + 1)); echo "[$(wib)] FAILED: $label ($CONSEC_FAIL in a row)"
        [ $CONSEC_FAIL -ge 3 ] && { echo "[$(wib)] 3 failed launches in a row: series stopped"; STOPPED=1; }
    else CONSEC_FAIL=0; fi
    sleep "$COOL_S"
}

DOTS=2000,5000,10000,20000,40000,80000,102400
METHODS=(stateless compute cpu)
rot() { local r=$1; local n=${#METHODS[@]}; for ((i = 0; i < n; i++)); do echo "${METHODS[$(( (i + r) % n ))]}"; done; }
common() { echo "--repeat 1 --shuffle $1 --cooldown-ms $SHUFFLE_COOL_MS"; }

case $PART in
e2)
    for r in 0 1 2; do
        seed=$((101 + r))
        for m in $(rot $r); do
            run "$TAG-flow-$m-r$r" 240 bench --method $m --dots $DOTS --bloom 1,0 $(common $seed)
            [ $m = cpu ] && run "$TAG-flow-cpu1-r$r" 300 bench --method cpu --threads 1 --dots $DOTS --bloom 1,0 $(common $seed)
        done
        for m in $(rot $r); do
            run "$TAG-assemble-$m-r$r" 90 bench --method $m --phase assemble --dots 20000,80000 $(common $seed)
            run "$TAG-death-$m-r$r"    90 bench --method $m --phase death    --dots 20000,80000 $(common $seed)
            run "$TAG-boss-$m-r$r"     90 bench --method $m --shape mandala --tier 2 --dots 20000,80000 $(common $seed)
        done
    done ;;
e1)
    for r in 0 1 2; do
        seed=$((201 + r))
        run "$TAG-e1flow-r$r" 900 bench --method stateless --dots $DOTS --dot-size 0.02,0.034,0.06 --res 0.5,1 --bloom 1,0 $(common $seed)
        run "$TAG-e1ent-r$r"  120 bench --method stateless --entities 40,100,400,1000 --dots 40000 $(common $seed)
    done ;;
e1t)
    for r in 0 1 2; do
        seed=$((301 + r))
        run "$TAG-e1lite-r$r" 300 bench --method stateless --dots 2001,5000,10000,20001 --dot-size 0.02,0.034,0.06 --res 1 --bloom 1 $(common $seed)
    done ;;
cap)
    for m in stateless compute cpu; do
        warm=""; [ $m != stateless ] && warm="--warm 60"
        for s in grid boss; do run "$TAG-cap-$s-$m" 60 capture --scene $s --tick 240 --method $m $warm --validate $CAPX; done
    done
    for sh in ring disc tri square diamond cross dart; do
        for d in 32 128 512; do run "$TAG-fld-$sh-d$d" 60 capture --field 8 --shape $sh --scale 0.6 --dots-per-entity $d --tick 240 --seed 1 --set dotSize=0.034 --validate $CAPX; done
    done
    for sh in mandala crab; do
        for d in 32 128 512; do run "$TAG-fld-$sh-d$d" 60 capture --field 2 --shape $sh --scale 2.1 --dots-per-entity $d --tick 240 --seed 1 --set dotSize=0.034 --validate $CAPX; done
    done ;;
cpuck)
    case "${BIG_CPU:-}" in ""|*[!0-9]*) echo "REFUSED: cpuck needs BIG_CPU (index of the fastest core)"; exit 2;; esac
    # CC-20261201-5 F2: BIG_CPU must be online and have the highest max frequency on this phone
    BIGF=$(A shell cat /sys/devices/system/cpu/cpu$BIG_CPU/cpufreq/cpuinfo_max_freq 2>/dev/null | tr -d '\r')
    ONL=$(A shell cat /sys/devices/system/cpu/cpu$BIG_CPU/online 2>/dev/null | tr -d '\r'); [ $BIG_CPU = 0 ] && ONL=1
    MAXF=$(A shell 'cat /sys/devices/system/cpu/cpu[0-9]*/cpufreq/cpuinfo_max_freq' 2>/dev/null | tr -d '\r' | sort -n | tail -1)
    { [ -n "$BIGF" ] && [ "$BIGF" = "$MAXF" ] && [ "$ONL" = 1 ]; } || { echo "REFUSED: cpu$BIG_CPU (max ${BIGF:-?}, online ${ONL:-?}) is not the fastest online core (max ${MAXF:-?})"; exit 2; }
    echo "BIG_CPU $BIG_CPU: $BIGF kHz (fastest), online"
    ARMS=(map1 heap1 pin1 heappin1 map8 heap8)
    arm_args() { case $1 in map1) echo "--threads 1";; heap1) echo "--threads 1 --set cpuHeap=1";; pin1) echo "--threads 1 --set cpuPin=$BIG_CPU";;
        heappin1) echo "--threads 1 --set cpuHeap=1 --set cpuPin=$BIG_CPU";; map8) echo "";; heap8) echo "--set cpuHeap=1";; esac; }
    for r in 0 1 2; do
        seed=$((401 + r)); n=${#ARMS[@]}
        for ((i = 0; i < n; i++)); do
            a=${ARMS[$(( ((i ^ (r & 1)) + 2 * r) % n ))]}   # F3: heap before map in repeat 1
            run "$TAG-cpuck-$a-r$r" 150 bench --method cpu $(arm_args $a) --dots 2000,10000,40000,102400 --bloom 1 $(common $seed)
        done
    done ;;
cpuck2)   # follow-up (plan review 12-01): cpuHeap=2 also copies the entity records and ranges to the heap
    ARMS=(map1 heapall1 heapall8)
    arm_args() { case $1 in map1) echo "--threads 1";; heapall1) echo "--threads 1 --set cpuHeap=2";; heapall8) echo "--set cpuHeap=2";; esac; }
    for r in 0 1 2; do
        seed=$((501 + r)); n=${#ARMS[@]}
        for ((i = 0; i < n; i++)); do
            a=${ARMS[$(( (i + r) % n ))]}
            run "$TAG-cpuck-$a-r$r" 150 bench --method cpu $(arm_args $a) --dots 2000,10000,40000,102400 --bloom 1 $(common $seed)
        done
    done ;;
nck)   # RE round 2 N1 (plan docs/cc/plan_nck_20261202.md)
    for r in 0 1 2; do
        seed=$((601 + r))
        if [ $(( r % 2 )) = 0 ]; then arms="def off"; else arms="off def"; fi
        for arm in $arms; do
            ax=""; [ $arm = off ] && ax="--compression off"
            for m in $(rot $r); do
                run "$TAG-nck-$m-$arm-r$r" 150 bench --method $m $ax --dots $DOTS --bloom 1,0 $(common $seed)
            done
        done
    done ;;
afbc)
    FLD="--field 8 --scale 0.6 --tick 240 --seed 1 --set dotSize=0.034 --validate"
    arm_args() { case $1 in orig) echo "";; nocomp) echo "--compression off";; comp) echo "--compression default";; sync) echo "--sync-validate";; esac; }
    for r in 0 1 2; do
        i=0
        for sh in diamond cross dart; do
            for d in 32 128 512; do
                if [ $(( (i + r) % 2 )) = 0 ]; then arms="orig nocomp"; else arms="nocomp orig"; fi
                [ $r = 0 ] && arms="$arms comp sync"
                for arm in $arms; do
                    run "$TAG-fld-$sh-d$d-$arm-r$r" 60 capture --shape $sh --dots-per-entity $d $FLD $(arm_args $arm)
                done
                i=$((i + 1))
            done
        done
    done ;;
*) echo "unknown part $PART"; exit 2 ;;
esac
FAILS=$(grep -cvE ',ok$|^label,' "$LAUNCHES")
echo "[$(wib)] $PART done: $(( $(wc -l < "$LAUNCHES") - 1 )) planned launches, $FAILS not ok (failed, gated, skipped); stopped early: $STOPPED"
[ "$FAILS" -gt 0 ] || [ $STOPPED = 1 ] && exit 1
exit 0
