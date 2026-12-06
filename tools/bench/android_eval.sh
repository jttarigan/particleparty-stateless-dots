#!/bin/bash
# android_eval.sh — drive the Android build from the Mac (adb). Every launch gets its own folder on the phone
# (files/bench/<RUNID>) and is judged only by that folder's status.txt; an unreadable state counts as a failure.
#
#   tools/bench/android_eval.sh SERIAL install [apk]          install (default android/build/ParticleParty.apk), log md5
#   tools/bench/android_eval.sh SERIAL env NAME               device/display/battery/thermal state -> results/android/NAME_env.txt
#   tools/bench/android_eval.sh SERIAL bench LABEL [args...]  one bench launch (args as for --bench, e.g. --method cpu --dots 2001,20001)
#   tools/bench/android_eval.sh SERIAL capture NAME [args...] one capture launch (args as for --capture)
#   tools/bench/android_eval.sh SERIAL stop                   force-stop and check the process is gone
#   tools/bench/android_eval.sh SERIAL apkmd5                 md5 of the installed base.apk
# Env: TIMEOUT_S (default 1200) per launch; PERFETTO=1 records gpu/cpu frequency during a bench launch.
# Results: results/android/<RUNID>/ (the pulled folder + env before/after + logcat + optional trace).
# Before a slot (LAB.md): ListAgents + tell every session the device and window; the author's go for the device.
set -uo pipefail
ADB=${ADB:-$HOME/platform-tools/adb}
PKG=com.josta.particleparty
ACT=$PKG/android.app.NativeActivity
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
OUTROOT=$ROOT/results/android
SERIAL=${1:?serial}; CMD=${2:?command}; shift 2
A() { "$ADB" -s "$SERIAL" "$@"; }
# a dying launch must not leave perfetto tracing into the next launches (CC-20261201-3 F9)
die() { [ -n "${trace:-}" ] && A shell "pkill -INT perfetto" >/dev/null 2>&1; echo "FAIL: $*" >&2; exit 1; }
# Never `A shell ... | grep -q` under pipefail: grep -q exits at the first match, adb gets SIGPIPE and the pipeline
# fails although the match succeeded (CC-20261128-1 #1). Capture the output, then grep it.
awake() { local o; o=$(A shell dumpsys power 2>/dev/null) || return 2; grep -q "mWakefulness=Awake" <<< "$o"; }
mkdir -p "$OUTROOT"

env_dump() {   # $1 = file
    {
        echo "# $(date -u +%Y-%m-%dT%H:%M:%SZ) serial $SERIAL"
        for p in ro.product.manufacturer ro.product.model ro.product.marketname ro.soc.model ro.build.fingerprint ro.build.version.release ro.build.version.sdk; do
            echo "$p=$(A shell getprop $p | tr -d '\r')"; done
        echo "## battery"; A shell dumpsys battery | tr -d '\r'
        echo "## thermal"; A shell dumpsys thermalservice | tr -d '\r' | sed -n '1,25p'
        echo "## power"; A shell dumpsys power | tr -d '\r' | grep -E "mWakefulness=|mStayOn|mScreenOffTimeoutSetting|mIsPowered|mBatteryLevel|mHoldingDisplaySuspendBlocker" | head -10
        echo "## display"; A shell dumpsys display | tr -d '\r' | grep -E "mActiveRenderFrameRate|mRefreshRate|renderFrameRate|mBrightness|mActiveSfDisplayMode" | head -8
        echo "## settings"; for k in "system screen_off_timeout" "global stay_on_while_plugged_in" "system screen_brightness" "system screen_brightness_mode" "global low_power"; do
            echo "$k=$(A shell settings get $k | tr -d '\r')"; done
        echo "## game"; A shell cmd game list-configs $PKG 2>/dev/null | tr -d '\r' | head -5
        echo "## app"; A shell dumpsys package $PKG | tr -d '\r' | grep -E "versionName|lastUpdateTime|pkgFlags" | head -4
        echo "apk_md5=$(apk_md5)"
        echo "## top"; A shell top -b -n 1 -m 12 | tr -d '\r' | head -20
    } > "$1" 2>&1
}

apk_md5() {   # md5 of the installed base.apk (empty if unreadable)
    local path; path=$(A shell pm path $PKG 2>/dev/null | tr -d '\r' | sed -n 's/^package://p' | head -1)
    [ -n "$path" ] && A shell md5sum "$path" 2>/dev/null | tr -d '\r' | awk '{print $1}'
}

app_pid() {   # prints the pid or nothing; exit 2 when the process list cannot be read
    local out rc
    out=$(A shell "pidof $PKG; echo rc=\$?" 2>/dev/null | tr -d '\r') || return 2   # stderr never counts as a pid (CC-20261201-3 F7)
    rc=$(grep -o 'rc=[0-9]*' <<< "$out" | cut -d= -f2)
    case "$rc" in 0|1) ;; *) return 2;; esac
    out=$(grep -v 'rc=' <<< "$out" || true)
    [[ "$out" =~ ^[0-9[:space:]]*$ ]] || return 2
    printf '%s' "$(echo $out)"   # trimmed pid list, or nothing
}

stop_app() {
    A shell am force-stop $PKG || return 2
    sleep 1
    local p; p=$(app_pid); local rc=$?
    [ $rc -ne 0 ] && { echo "process list unreadable after stop"; return 2; }
    [ -n "$p" ] && { echo "still running: $p"; return 1; }
    echo "stopped (no $PKG process)"
}

launch() {   # $1 = kind (bench|capture), $2 = name/label, rest = args
    local kind=$1 name=$2; shift 2
    local runid; runid="$(date -u +%Y%m%dT%H%M%SZ)-$name"
    local out=$OUTROOT/$runid
    [ -e "$out" ] && die "result folder exists: $out"
    mkdir -p "$out"
    local files=/sdcard/Android/data/$PKG/files
    local dev_dir arg
    if [ $kind = bench ]; then dev_dir=$files/bench/$runid; arg="--bench $runid --label $name $*"
    else dev_dir=$files/captures/$runid; arg="--capture $runid/$name.png $*"; fi
    # preconditions: screen awake (a stopped activity's process is frozen), nothing of ours running
    awake || die "screen not awake (unlock the phone, keep it on)"
    local p; p=$(app_pid) || die "process list unreadable"
    [ -n "$p" ] && die "$PKG already running ($p): stop it first"
    env_dump "$out/env_before.txt"
    A logcat -c
    local trace=""
    # a killed driver must not leave the app or perfetto running on the phone
    trap 'stop_app >/dev/null 2>&1; [ -n "$trace" ] && A shell "pkill -INT perfetto" >/dev/null 2>&1; echo "interrupted: $runid" | tee -a "$out/notes.txt"; exit 130' INT TERM
    if [ "${PERFETTO:-0}" = 1 ]; then
        trace=/data/misc/perfetto-traces/pp_$runid.pftrace
        A shell perfetto --background --txt -o $trace -c - < "$ROOT/tools/bench/perfetto_freq.pbtx" > "$out/perfetto_start.txt" 2>&1 || echo "perfetto failed to start" | tee -a "$out/notes.txt"
    fi
    echo "launch $runid: $arg"
    A shell am start -S -W -n $ACT -e args "'$arg'" > "$out/am_start.txt" 2>&1 || die "am start failed"
    sleep 3
    local acts; acts=$(A shell dumpsys activity activities 2>/dev/null)
    if [ -n "$(app_pid)" ] && ! grep -q "topResumedActivity.*$PKG" <<< "$acts"; then
        echo "WARNING: activity not resumed on top" | tee -a "$out/notes.txt"; fi   # (a short capture may already be done)
    local t0; t0=$(date +%s)
    local status=""
    while :; do
        sleep 5
        status=$(A shell cat "$dev_dir/status.txt" 2>/dev/null | tr -d '\r')
        case "$status" in done*|error*) break;; esac
        if [ $(( $(date +%s) - t0 )) -gt "${TIMEOUT_S:-1200}" ]; then status="timeout after ${TIMEOUT_S:-1200} s (last: ${status:-none})"; break; fi
        p=$(app_pid); local rc=$?
        [ $rc -ne 0 ] && { status="process list unreadable (last: ${status:-none})"; break; }
        [ -z "$p" ] && { sleep 2; status=$(A shell cat "$dev_dir/status.txt" 2>/dev/null | tr -d '\r'); case "$status" in done*|error*) ;; *) status="process gone (last: ${status:-none})";; esac; break; }
        awake; case $? in 1) echo "WARNING: screen went off at $(date -u +%H:%M:%SZ)" | tee -a "$out/notes.txt";;
                          2) echo "WARNING: screen state unreadable at $(date -u +%H:%M:%SZ)" | tee -a "$out/notes.txt";; esac
    done
    awake; case $? in 1) echo "WARNING: screen went off (at the end, $(date -u +%H:%M:%SZ))" | tee -a "$out/notes.txt";;
                      2) echo "WARNING: screen state unreadable (at the end, $(date -u +%H:%M:%SZ))" | tee -a "$out/notes.txt";; esac
    if [ -n "$trace" ]; then
        A shell "pkill -INT perfetto"
        for i in $(seq 1 20); do [ -z "$(A shell pidof perfetto 2>/dev/null | tr -d '\r')" ] && break; sleep 1; done
        if A pull $trace "$out/" > /dev/null 2>&1 && [ -s "$out/$(basename $trace)" ]; then A shell rm -f $trace
        else echo "WARNING: perfetto trace not pulled (left on the phone: $trace)" | tee -a "$out/notes.txt"; fi
    fi
    local pulled=0
    for i in 1 2 3; do A pull "$dev_dir/." "$out/" > /dev/null 2>&1 && { pulled=1; break; }; sleep 3; done
    [ $pulled = 1 ] || echo "pull failed" | tee -a "$out/notes.txt"
    A logcat -d -s ParticleParty:* vulkan:* DEBUG:* AndroidRuntime:* > "$out/logcat.txt" 2>&1
    # the app logs pause/stop/window loss while its work runs (CC-20261201-3 F5); such a timed launch is invalid
    grep -h "LIFECYCLE WARNING" "$out/logcat.txt" 2>/dev/null | sed 's/^.*LIFECYCLE/WARNING: LIFECYCLE/' >> "$out/notes.txt" || true
    # validation errors logged after the app wrote its count (e.g. at teardown) must not pass as 0 (CC-20261201-2 P2-2)
    local verr; verr=$(grep -c "VALIDATION ERROR" "$out/logcat.txt" 2>/dev/null); verr=${verr:-0}
    [ "$verr" -gt 0 ] && echo "WARNING: $verr VALIDATION ERROR lines in logcat" | tee -a "$out/notes.txt"
    local stopped=1
    stop_app > "$out/stop.txt" 2>&1 || { stopped=0; echo "WARNING: $(cat "$out/stop.txt")" | tee -a "$out/notes.txt"; }
    env_dump "$out/env_after.txt"
    trap - INT TERM
    # the launch is judged by the PULLED status.txt (the copy on the Mac), not by the last poll
    local local_status; local_status=$(tr -d '\r' < "$out/status.txt" 2>/dev/null)
    if [ $pulled = 0 ] || [ -z "$local_status" ]; then status="pull failed (last poll: ${status:-none})"
    elif [ "$local_status" != "$status" ]; then case "$status" in done*|error*) status="status mismatch (poll: $status, pulled: $local_status)";; esac; fi
    [ $stopped = 0 ] && case "$status" in done*) status="stop failed after: $status";; esac
    # a timed launch whose screen went off (or could not be read) is invalid: its frames may be throttled or frozen
    if [ $kind = bench ] && grep -qE "screen went off|screen state unreadable|activity not resumed on top|LIFECYCLE WARNING" "$out/notes.txt" 2>/dev/null; then
        case "$status" in done*) status="screen-off/background during: $status";; esac; fi
    if [ "$verr" -gt 0 ]; then case "$status" in done*) status="validation errors in logcat ($verr) after: $status";; esac; fi
    echo "$status" > "$out/status_final.txt"
    echo "$runid: $status -> $out"
    case "$status" in done*) return 0;; *) return 1;; esac
}

case $CMD in
    install)
        apk=${1:-$ROOT/android/build/ParticleParty.apk}
        [ -f "$apk" ] || die "no $apk (android/build.sh)"
        want=$(md5 -q "$apk"); echo "local $want $apk"
        ok=0
        for i in 1 2 3; do A install -r --no-incremental "$apk" && { ok=1; break; }; echo "retry $i"; sleep 3; done
        [ $ok = 1 ] || die "install failed 3 times"
        # the installed base.apk must be this file (timing and validation APKs share package and version)
        path=$(A shell pm path $PKG | tr -d '\r' | sed -n 's/^package://p' | head -1)
        got=$(A shell md5sum "$path" | tr -d '\r' | awk '{print $1}')
        echo "device $got $path"
        [ -n "$got" ] && [ "$got" = "$want" ] || die "installed APK md5 $got != $want"
        pk=$(A shell dumpsys package $PKG 2>/dev/null); grep -E "versionName|lastUpdateTime" <<< "$pk" | head -2 ;;
    env) env_dump "$OUTROOT/${1:?name}_env.txt"; cat "$OUTROOT/$1_env.txt" ;;
    bench) launch bench "${1:?label}" "${@:2}" ;;
    capture) launch capture "${1:?name}" "${@:2}" ;;
    stop) stop_app ;;
    apkmd5) apk_md5 ;;
    *) die "unknown command $CMD" ;;
esac
