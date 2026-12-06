# Sourced by the Mac-measured run scripts (mac_eval1.sh, mac_eval2.sh, mac_spin_control.sh): gates that fail CLOSED
# and the shared per-sweep runner. A reading that is empty or not an integer refuses the run (LAB.md: a gate that
# passes on an empty read is no gate). Model: EchoHunt tools/mac_gates.sh. Test: tools/bench/test_mac_gates.sh
#   ma_parse          stdin = `ioreg -rn AppleSmartBattery`; prints InstantAmperage in signed mA (exact integers in
#                     python3, not awk doubles); exit 1 if absent, unreadable or not a plausible 64-bit reading
#   watt_parse        stdin = `pmset -g ac`; prints the adapter wattage; exit 1 if absent
#   powermode_parse   stdin = `pmset -g`; prints the active powermode; exit 1 if absent
#   ma                ma_parse on the live reading
#   gate_range <name> <value> <lo> <hi>   0 if lo <= value <= hi, else prints why and returns 1 (bad bounds: 1)
#   precheck          full wake, charger >= 35 W, powermode 0, battery |mA| <= 100 (waits up to 5 min); 1 = refuse
#   run <sweep.py args>   one sweep; needs SWEEP, WIN; optional CAP_END (epoch end of a fixed powermetrics capture;
#                     a sweep ending after it is logged ok-nopm) and CAP_ABORT=1 (refuse every sweep past CAP_END).
#                     The first REFUSED or FAILED sweep aborts the series: later sweeps are logged SKIPPED.
#                     NBAD counts sweeps that are not ok; the caller exits non-zero if NBAD > 0.
ma_parse() {
  python3 -c '
import re, sys
m = re.search(r"^[ \t|]*\"InstantAmperage\"[ \t]*=[ \t]*(-?\d+)[ \t]*$", sys.stdin.read(), re.M)
if not m:
    sys.exit(1)
v = int(m.group(1))
if not -2**31 < v < 2**64:
    sys.exit(1)
if v >= 2**63:
    v -= 2**64
if not -2**31 < v < 2**31:
    sys.exit(1)
print(v)'
}
watt_parse() { python3 -c '
import re, sys
m = re.search(r"^[ \t]*Wattage[ \t]*=[ \t]*(\d+)W[ \t]*$", sys.stdin.read(), re.M)
sys.exit(1) if not m else print(int(m.group(1)))'; }
powermode_parse() { python3 -c '
import re, sys
m = re.search(r"^[ \t]*powermode[ \t]+(\d+)[ \t]*$", sys.stdin.read(), re.M)
sys.exit(1) if not m else print(int(m.group(1)))'; }
ma() { ioreg -rn AppleSmartBattery | ma_parse; }
gate_range() {
  # At most 9 digits: the shell cannot compare beyond 64 bits (a raw unsigned battery reading must not pass).
  local re='^-?[0-9]{1,9}$'
  if ! [[ "$3" =~ $re && "$4" =~ $re ]]; then echo "refused: $1 bounds invalid ('$3'..'$4')"; return 1; fi
  if ! [[ "$2" =~ $re ]]; then echo "refused: $1 unreadable ('$2')"; return 1; fi
  if [ "$2" -lt "$3" ] || [ "$2" -gt "$4" ]; then echo "refused: $1 = $2, outside $3..$4"; return 1; fi
  return 0
}
wait_battery() { # wait up to 5 min for |mA| <= 100 (current lags after all-core sweeps: -115 mA at the 80 % limit, 10-25)
  local n=0
  while :; do
    BATT_MA=$(ma) && gate_range "battery mA" "$BATT_MA" -100 100 >/dev/null && return 0
    n=$((n+1)); [ $n -ge 60 ] && break
    sleep 5
  done
  gate_range "battery mA" "$BATT_MA" -100 100
}
precheck() {
  pmset -g systemstate | grep -q Graphics || { echo "refused: dark wake (no Graphics in systemstate)"; return 1; }
  gate_range "charger W" "$(pmset -g ac | watt_parse)" 35 1000 || return 1
  gate_range "powermode" "$(pmset -g | powermode_parse)" 0 0 || return 1
  wait_battery || return 1
  echo "precheck ok: battery $BATT_MA mA"
}
NBAD=0; ABORT=0; CAP_END=""; CAP_ABORT=0
run() {
  local label=$2 why t0 st=ok
  t0=$(date +%s)
  if [ $ABORT = 1 ]; then echo "$label,$t0,$t0,SKIPPED" >> "$WIN"; NBAD=$((NBAD+1)); return 1; fi
  if [ -n "$CAP_END" ] && [ $CAP_ABORT = 1 ] && [ $t0 -ge $CAP_END ]; then
    why="refused: past the powermetrics capture end ($CAP_END)"
  else
    why=$(wait_battery) && why=""
  fi
  t0=$(date +%s)
  if [ -n "$why" ]; then
    echo "[$(TZ=Asia/Jakarta date '+%H:%M:%S') WIB] REFUSED ($why), series aborted: $*"
    echo "$label,$t0,$t0,REFUSED" >> "$WIN"; NBAD=$((NBAD+1)); ABORT=1; return 1
  fi
  echo "[$(TZ=Asia/Jakarta date '+%H:%M:%S') WIB] battery $(ma) mA: $*"
  eval "$SWEEP $*" || { st=FAILED; NBAD=$((NBAD+1)); ABORT=1; echo "FAILED, series aborted: $*"; }
  local t1=$(date +%s)
  [ $st = ok ] && [ -n "$CAP_END" ] && [ $t1 -gt $CAP_END ] && { st=ok-nopm; echo "note: $label ended after the capture end"; }
  echo "$label,$t0,$t1,$st" >> "$WIN"
  sleep ${SETTLE:-10}    # let clocks and power settle between sweeps
  [ $st != FAILED ]
}
