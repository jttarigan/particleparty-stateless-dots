#!/bin/zsh
# Checks of tools/bench/mac_gates.sh (no hardware read); exit 0 = all passed. Runs under zsh like the run scripts.
cd "$(dirname "$0")" || exit 1
. ./mac_gates.sh
n=0; bad=0
want() { # want <0|1> <command...>
  local w=$1; shift; "$@" >/dev/null 2>&1; local rc=$?; n=$((n+1))
  if [ "$rc" != "$w" ]; then echo "FAIL: $* -> $rc, wants $w"; bad=$((bad+1)); fi
}
parse() { # parse <ioreg text> <wanted output or "FAIL">
  local out rc; out=$(printf '%s\n' "$1" | ma_parse); rc=$?; n=$((n+1))
  if [ "$2" = FAIL ]; then [ $rc != 0 ] || { echo "FAIL: parse '$1' -> '$out', wants refusal"; bad=$((bad+1)); }
  else [ $rc = 0 ] && [ "$out" = "$2" ] || { echo "FAIL: parse '$1' -> '$out' rc $rc, wants $2"; bad=$((bad+1)); }; fi
}
parse '    "InstantAmperage" = 0' 0
parse '    "InstantAmperage" = 57' 57
parse '    "InstantAmperage" = 18446744073709551615' -1          # awk doubles print 0 here
parse '    "InstantAmperage" = 18446744073709550592' -1024
parse '    "InstantAmperage" = 18446744073709551501' -115
parse '    "InstantAmperage" = -42' -42
parse '' FAIL                                                    # empty read (no battery service)
parse '    "Amperage" = 12' FAIL
parse '    "InstantAmperage" = ' FAIL
parse '    "InstantAmperage" = abc' FAIL
parse '    "InstantAmperage" = 9223372036854775807' FAIL         # huge positive: not a real current
parse '    "InstantAmperage" = 18446744073709551666' FAIL        # >= 2^64 must not wrap into 0..100
parse '  |   "InstantAmperage" = 18446744073709551565' -51       # ioreg tree prefix
parse '"BatteryData" = {"PMUConfigured"=1,"InstantAmperage"=5}' FAIL   # only a standalone key line counts
pw() { local out rc; out=$(printf '%s\n' "$2" | $1); rc=$?; n=$((n+1))
  if [ "$3" = FAIL ]; then [ $rc != 0 ] || { echo "FAIL: $1 '$2' -> '$out'"; bad=$((bad+1)); }
  else [ $rc = 0 ] && [ "$out" = "$3" ] || { echo "FAIL: $1 '$2' -> '$out' rc $rc, wants $3"; bad=$((bad+1)); }; fi; }
pw watt_parse ' Wattage = 140W' 140
pw watt_parse ' Family Code = 0xe000400a' FAIL
pw watt_parse '' FAIL
pw powermode_parse ' powermode            0' 0
pw powermode_parse ' lowpowermode         0' FAIL
pw powermode_parse '' FAIL
want 0 gate_range amps 0 -100 100
want 0 gate_range amps -100 -100 100
want 0 gate_range amps 100 -100 100
want 1 gate_range amps -101 -100 100
want 1 gate_range amps 101 -100 100
want 1 gate_range amps "" -100 100
want 1 gate_range amps abc -100 100
want 1 gate_range amps 18446744073709551000 -100 100   # unconverted unsigned reading
want 1 gate_range amps 0 "" 100                         # bad bounds refuse
want 1 gate_range amps 0 -100 1.5
# run(): stubbed sweeps and readings, no hardware, no sleeps
T=$(mktemp -d); WIN=$T/win.csv; SETTLE=0
sleep() { :; }
rows() { tr '\n' ' ' < $WIN | sed 's/ $//'; }
chk() { n=$((n+1)); [ "$1" = "$2" ] || { echo "FAIL: run case $3: '$1', wants '$2'"; bad=$((bad+1)); }; }
st() { cut -d, -f1,4 $WIN | tr '\n' ' ' | sed 's/ $//'; }
ma() { echo 42; }
: > $WIN; NBAD=0; ABORT=0; CAP_END=""; CAP_ABORT=0; SWEEP=true
run --label a; run --label b; chk "$(st) $NBAD" "a,ok b,ok 0" all-ok
: > $WIN; NBAD=0; ABORT=0; SWEEP=false
run --label a; run --label b; chk "$(st) $NBAD" "a,FAILED b,SKIPPED 2" failed-aborts
: > $WIN; NBAD=0; ABORT=0; SWEEP=true; ma() { return 1; }
run --label a; run --label b; chk "$(st) $NBAD" "a,REFUSED b,SKIPPED 2" unreadable-battery
: > $WIN; NBAD=0; ABORT=0; ma() { echo -115; }
run --label a; chk "$(st) $NBAD" "a,REFUSED 1" draining
: > $WIN; NBAD=0; ABORT=0; ma() { echo 0; }; CAP_END=$(( $(date +%s) - 1 )); CAP_ABORT=0
run --label a; chk "$(st) $NBAD" "a,ok-nopm 0" past-capture-logged
: > $WIN; NBAD=0; ABORT=0; CAP_ABORT=1
run --label a; chk "$(st) $NBAD" "a,REFUSED 1" past-capture-refused
rm -rf $T
echo "$n checks, $bad failed"; [ "$bad" = 0 ]
