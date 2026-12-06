#!/bin/bash
# ParticleParty 12-01 fold8 slot (Main: 18:30-20:30 WIB, started early on the author's handover). Orchestration only:
# the CC'd android_eval.sh / android_series.sh / android_eval3.py do the work (CC-20261201-1/-2/-3, commit 87d0220;
# APKs built from 87d0220). Run under ONE caffeinate -is, Mac on AC, full wake.
#   chain8.sh SERIAL
# timing APK -> e2 -> e1t -> validation APK -> cap (default compression) -> stop. eval3 later (Mac GPU). Uninstall by hand
# after the pulls are checked. Each series stops without retry on any gate failure (LAB fold8 rule).
set -uo pipefail
cd .
S=${1:?serial}; TAG=fold8
END=$(TZ=Asia/Jakarta date -j -f '%Y-%m-%d %H:%M' "2026-12-01 20:22" +%s)
wib() { TZ=Asia/Jakarta date '+%H:%M:%S WIB'; }
echo "[$(wib)] chain8 start; deadline $END; systemstate: $(pmset -g systemstate | tr '\n' ' '); ac: $(pmset -g ac | grep -i -m1 watt); $(pmset -g | grep powermode)"
echo "runner nice $(ps -o nice= -p $$)"
tools/bench/android_eval.sh "$S" install android/build/ParticleParty.apk || { echo "[$(wib)] timing install FAILED"; exit 1; }
PERFETTO=0 tools/bench/android_series.sh "$S" "$TAG" e2 "$END"; rc=$?; echo "[$(wib)] e2 exit $rc"
[ $rc = 2 ] && { echo "[$(wib)] e2 REFUSED: stop"; tools/bench/android_eval.sh "$S" stop; exit 2; }
PERFETTO=0 tools/bench/android_series.sh "$S" "$TAG" e1t "$END"; rc=$?; echo "[$(wib)] e1t exit $rc"
sleep 30
tools/bench/android_eval.sh "$S" install android/build/ParticleParty-validation.apk || { echo "[$(wib)] validation install FAILED"; exit 1; }
PERFETTO=0 tools/bench/android_series.sh "$S" "$TAG" cap "$END"; rc=$?; echo "[$(wib)] cap exit $rc"
tools/bench/android_eval.sh "$S" stop
echo "[$(wib)] device part done"
# eval3 (Mac GPU re-render) runs later by hand, with Main's OK (the author's Mac game holds the GPU now)
echo "[$(wib)] chain8 end"
