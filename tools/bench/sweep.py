#!/usr/bin/env python3
"""Mac sweep driver for the offscreen cost benchmark (paper evaluation 1).

Records the machine state the lab rules ask for (charger wattage, battery current, wake state, displays, load, top
processes), then runs the app's --bench mode once per repeat with the whole grid, and writes summary.md next to the
results. Results go to results/bench/<UTC stamp>-<label>/ by default.

  tools/bench/sweep.py --label m5-flow --dots 2000,5000,10000,20000,40000,80000 --dot-size 0.02,0.034,0.06 \
      --res 0.5,1 --bloom 1,0 --repeat 3

Preconditions (LAB.md, Mac-measured runs): charger >= 35 W, battery current within +-100 mA, full wake ("Graphics" in
pmset -g systemstate). They are checked and written to env.txt; --strict aborts when one fails.
"""
import argparse, datetime, os, pathlib, re, subprocess, sys, time

ROOT = pathlib.Path(__file__).resolve().parents[2]

def sh(cmd, timeout=30):
    try:
        return subprocess.run(cmd, shell=True, capture_output=True, text=True, timeout=timeout).stdout
    except Exception as e:  # noqa: BLE001
        return f"<{cmd!r} failed: {e}>"

def battery_ma():
    """Signed battery current in mA (exact integers; raw values above 2^63 are negative). None = unreadable."""
    m = re.search(r'^[ \t|]*"InstantAmperage"[ \t]*=[ \t]*(-?\d+)[ \t]*$', sh("ioreg -rn AppleSmartBattery"), re.M)
    if not m:
        return None
    v = int(m.group(1))
    if not -2**31 < v < 2**64:
        return None
    if v >= 2**63:
        v -= 2**64
    return v if -2**31 < v < 2**31 else None

def wattage(ac):
    m = re.search(r"^[ \t]*Wattage[ \t]*=[ \t]*(\d+)W[ \t]*$", ac, re.M)
    return int(m.group(1)) if m else None

def powermode():
    """Active power mode from `pmset -g` (0 = normal; 1 = Low Power Mode, the Pro's battery setting). None = unreadable."""
    m = re.search(r"^[ \t]*powermode[ \t]+(\d+)[ \t]*$", sh("pmset -g"), re.M)
    return int(m.group(1)) if m else None

def gpu_recoveries():
    """recoveryCount of every IOAccelerator (list, one per accelerator node at depth 1); None if any accelerator's
    count is missing or no accelerator is listed (the caller fails closed)."""
    txt = sh("ioreg -r -d 1 -c IOAccelerator")
    n_acc = len(re.findall(r"^\+-o ", txt, re.M))
    vals = [int(v) for v in re.findall(r'"recoveryCount"\s*=\s*(\d+)', txt)]
    return vals if n_acc > 0 and len(vals) == n_acc else None

def git_state():
    head = sh(f"git -C '{ROOT}' rev-parse --short HEAD").strip() or "unreadable"
    dirty = sh(f"git -C '{ROOT}' status --porcelain --untracked-files=no").strip()
    return head + (" (dirty: " + ", ".join(l[3:] for l in dirty.splitlines()) + ")" if dirty else " (clean)")

def env_report():
    lines = []
    now = datetime.datetime.now(datetime.timezone.utc)
    wib = now + datetime.timedelta(hours=7)
    lines.append(f"utc {now.isoformat()}  wib {wib.strftime('%Y-%m-%d %H:%M')}")
    lines.append(sh("sw_vers").strip())
    lines.append("hw.model " + sh("sysctl -n hw.model").strip() + "  cpu " + sh("sysctl -n machdep.cpu.brand_string").strip())
    ac_raw = sh("pmset -g ac")
    ac = re.sub(r"(Serial (?:Number|String)\s*=\s*).*", r"\1[redacted]", ac_raw)   # the charger's serial is not for public logs
    lines.append("pmset -g ac:\n" + ac.strip())
    lines.append("pmset -g batt:\n" + sh("pmset -g batt").strip())
    ma = battery_ma()
    lines.append(f"battery InstantAmperage mA: {ma}")
    pm = powermode()
    lines.append(f"pmset powermode: {pm}")
    rc = gpu_recoveries()
    lines.append(f"gpu recoveryCount (before): {rc}")
    state = sh("pmset -g systemstate")
    lines.append("pmset -g systemstate:\n" + state.strip())
    disp = sh("system_profiler SPDisplaysDataType", timeout=60)
    keep = [l.strip() for l in disp.splitlines() if re.search(r"Resolution|UI Looks like|Display Type|Main Display|Refresh|Connection Type|^\s{4,}\S.*:$", l)]
    lines.append("displays:\n" + "\n".join(keep))
    lines.append("loadavg " + sh("sysctl -n vm.loadavg").strip())
    lines.append("top processes (%cpu):\n" + sh("ps -Aro %cpu,comm | head -9").strip())
    checks = {
        "charger >= 35 W": (wattage(ac_raw) or 0) >= 35,
        "battery current within +-100 mA": ma is not None and abs(ma) <= 100,
        "full wake (Graphics in systemstate)": "Graphics" in state,
        "powermode 0 (normal power mode)": pm == 0,
        "gpu recoveryCount readable": rc is not None,
    }
    for k, ok in checks.items():
        lines.append(f"check {'PASS' if ok else 'FAIL'}: {k}")
    return "\n".join(lines) + "\n", all(checks.values()), rc

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--app", help="ParticleParty binary (default: Release, else Debug, under build/dd)")
    ap.add_argument("--out", help="results directory (default results/bench/<stamp>-<label>)")
    ap.add_argument("--label", default="sweep")
    ap.add_argument("--entities", default="100")
    ap.add_argument("--dots", default="2000,5000,10000,20000,40000,80000")
    ap.add_argument("--dots-per-entity", default=None)
    ap.add_argument("--shape", default="ring")
    ap.add_argument("--tier", default="0")
    ap.add_argument("--dot-size", default="0.034")
    ap.add_argument("--res", default="1")
    ap.add_argument("--bloom", default="1")
    ap.add_argument("--phase", default="flow")
    ap.add_argument("--size", default="1170x2532", help="offscreen target; the iPhone 12 panel by default")
    ap.add_argument("--frames", default=None, help="frames per pass (default: the app's phase default: flow 300, assemble 150, death 120)")
    ap.add_argument("--tick", default=None, help="tick to start measuring at (default: the phase default)")
    ap.add_argument("--min-ms", default="1000")
    ap.add_argument("--warm-ms", default="500")
    ap.add_argument("--inflight", default="1")
    ap.add_argument("--repeat", type=int, default=3)
    ap.add_argument("--seed", default="12345")
    ap.add_argument("--method", default="stateless", help="dot method: stateless | cpu | compute (evaluation 2)")
    ap.add_argument("--threads", help="cpu method: integration worker threads (default all cores)")
    ap.add_argument("--cpu-spin-us", help="diagnostic: busy-wait this long on the CPU before every frame")
    ap.add_argument("--set", action="append", default=[], help="knob=value, repeatable")
    ap.add_argument("--strict", action="store_true", help="abort when a lab precondition fails")
    ap.add_argument("--dry-run", action="store_true", help="print the checks and commands only; writes nothing")
    ap.add_argument("--allow-debug", action="store_true", help="allow a non-Release binary (never with --strict)")
    a = ap.parse_args()

    if a.strict and a.allow_debug:
        sys.exit("--allow-debug cannot be used with --strict")
    cfgs = ("Release", "Debug") if a.allow_debug else ("Release",)
    app = a.app
    if not app:
        for cfg in cfgs:
            p = ROOT / "build/dd/Build/Products" / cfg / "ParticleParty.app/Contents/MacOS/ParticleParty"
            if p.exists():
                app = str(p); break
    if not app or not os.path.exists(app):
        sys.exit("no Release app binary; build ParticlePartyMac Release first (see README), or --allow-debug for development")
    if "/Release/" not in os.path.realpath(app) and not a.allow_debug:
        sys.exit(f"{app} is not a Release build: refusing (--allow-debug for development numbers, never with --strict)")
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    out = pathlib.Path(a.out) if a.out else ROOT / "results/bench" / f"{stamp}-{a.label}"
    if not a.dry_run:
        if out.exists() and any(out.iterdir()):
            sys.exit(f"{out} exists and is not empty: refusing to mix runs")
        out.mkdir(parents=True, exist_ok=True)

    report, ok, rc0 = env_report()
    report += f"app {app} (mtime {datetime.datetime.fromtimestamp(os.path.getmtime(app), datetime.timezone.utc).isoformat()}, md5 {sh(f'md5 -q {app!r}').strip()})\n"
    report += "git " + git_state() + "\n"
    report += "args " + " ".join(sys.argv[1:]) + "\n"
    print(report)

    def invalid(reason, code=1):
        """Mark the run INVALID (env.txt check FAIL + INVALID.txt) and stop; nothing is summarized."""
        line = f"check FAIL: {reason}: run INVALID\n"
        print(line, end="")
        if not a.dry_run:
            with open(out / "env.txt", "a") as f:
                f.write(line)
            (out / "INVALID.txt").write_text(line)
        sys.exit(code)

    if not a.dry_run:
        (out / "env.txt").write_text(report)
    if not ok:
        msg = "lab precondition FAILED (see env.txt)"
        if a.strict:
            invalid(msg)
        print("WARNING: " + msg + "; continuing (development numbers, not for the paper)")
        if not a.dry_run:
            (out / "INVALID.txt").write_text(f"{msg}: development numbers, not for the paper\n")

    base = [app, "--bench", str(out), "--entities", a.entities, "--shape", a.shape, "--tier", a.tier,
            "--dot-size", a.dot_size, "--res", a.res, "--bloom", a.bloom, "--phase", a.phase, "--size", a.size,
            "--min-ms", a.min_ms, "--warm-ms", a.warm_ms, "--inflight", a.inflight, "--seed", a.seed, "--method", a.method]
    if a.threads:
        base += ["--threads", a.threads]
    if a.cpu_spin_us:
        base += ["--cpu-spin-us", a.cpu_spin_us]
    if a.frames:
        base += ["--frames", a.frames]
    if a.tick:
        base += ["--tick", a.tick]
    if a.dots_per_entity:
        base += ["--dots-per-entity", a.dots_per_entity]
    else:
        base += ["--dots", a.dots]
    for kv in a.set:
        base += ["--set", kv]
    if a.dry_run:
        for r in range(a.repeat):
            print("  " + " ".join(base + ["--label", f"{a.label}_r{r}"]))
        print("dry run: nothing written")
        return
    log = open(out / "sweep.log", "a")
    t0 = time.time()
    for r in range(a.repeat):
        cmd = base + ["--label", f"{a.label}_r{r}"]
        line = f"[{datetime.datetime.now(datetime.timezone.utc).isoformat()}] repeat {r}: loadavg {sh('sysctl -n vm.loadavg').strip()}\n  {' '.join(cmd)}\n"
        print(line, end=""); log.write(line); log.flush()
        p = subprocess.run(cmd, capture_output=True, text=True)
        print(p.stdout, end=""); log.write(p.stdout)
        if p.returncode != 0:
            print(p.stderr); log.write(p.stderr); log.close()
            invalid(f"bench failed with {p.returncode} in repeat {r} (earlier repeats' CSVs are partial)")
    log.write(f"done in {time.time() - t0:.1f} s\n")
    rc1 = gpu_recoveries()
    gpu_ok = rc0 is not None and rc1 is not None and rc1 == rc0
    line = f"gpu recoveryCount before {rc0} after {rc1}: {'ok' if gpu_ok else 'CHANGED OR UNREADABLE: run INVALID'}\n"
    print(line, end=""); log.write(line); log.close()
    with open(out / "env.txt", "a") as f:
        f.write(line)
    if not gpu_ok:
        invalid("GPU recovery count changed or unreadable (LAB.md: one GPU for every pane)")
    s = subprocess.run([sys.executable, str(ROOT / "tools/bench/summarize.py"), str(out)])
    if s.returncode != 0:
        invalid(f"summarize.py failed with {s.returncode}")
    print(f"results: {out}")

if __name__ == "__main__":
    main()
