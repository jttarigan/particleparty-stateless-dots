#!/usr/bin/env python3
"""iOS sweep driver: runs the app's --bench grid on a paired device through devicectl, once per repeat, then pulls the
results from the app's Documents/bench/<label> folder.

  tools/bench/device_sweep.py --udid <udid-iphone12> --label iphone12-flow --repeat 3 \
      --dots 2000,5000,10000,20000,40000,80000 --dot-size 0.02,0.034,0.06 --res 0.5,1 --bloom 1,0

Also: --paced SECONDS runs the game mode on screen with the frame log for that long (instead of the bench), and
--pull-only just copies Documents/bench/<label> and Documents/logs. --method stateless|cpu|compute picks the dot method
(evaluation 2; --threads N for the cpu method's workers).
Needs the app installed (see README). The app exits by itself when a run ends; this script polls the process list.
"""
import argparse, datetime, json, pathlib, subprocess, sys, time

ROOT = pathlib.Path(__file__).resolve().parents[2]
BUNDLE = "com.josta.particleparty"

def run(cmd, timeout=600, check=False):
    p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
    if check and p.returncode != 0:
        sys.exit(f"failed ({p.returncode}): {' '.join(cmd)}\n{p.stderr}")
    return p

def devicectl(*args, json_out=None, timeout=600):
    cmd = ["xcrun", "devicectl"] + list(args)
    if json_out:
        cmd += ["--json-output", str(json_out)]
    return run(cmd, timeout=timeout)

def app_running(udid, scratch):
    j = scratch / "procs.json"
    devicectl("device", "info", "processes", "--device", udid, json_out=j, timeout=120)
    try:
        data = json.loads(j.read_text())
    except Exception:  # noqa: BLE001
        return None
    for p in data.get("result", {}).get("runningProcesses", []):
        path = p.get("executable", "") or ""
        if "ParticleParty.app" in path:
            return p.get("processIdentifier")
    return 0

def launch(udid, args, log):
    cmd = ["xcrun", "devicectl", "device", "process", "launch", "--terminate-existing", "--device", udid, BUNDLE] + args
    log.write(f"[{datetime.datetime.now(datetime.timezone.utc).isoformat()}] {' '.join(cmd)}\n"); log.flush()
    for attempt in range(3):
        p = run(cmd, timeout=180)
        if p.returncode == 0:
            return True
        log.write(f"launch attempt {attempt + 1} failed: {p.stderr.strip()[:400]}\n"); log.flush()
        time.sleep(5)
    return False

def terminate(udid, scratch, log):
    """Kill the app on the device (a hung run must not stay in front: it looks like a frozen phone)."""
    pid = app_running(udid, scratch)
    if pid:
        p = devicectl("device", "process", "terminate", "--device", udid, "--pid", str(pid), timeout=120)
        log.write(f"terminated pid {pid}: rc {p.returncode}\n"); log.flush()

def wait_exit(udid, scratch, log, max_s=3600):
    t0 = time.time()
    time.sleep(8)
    misses = 0
    while time.time() - t0 < max_s:
        pid = app_running(udid, scratch)
        if pid == 0:
            misses += 1
            if misses >= 2:
                return True
        elif pid is None:
            log.write("process list unreadable (Wi-Fi?), retrying\n"); log.flush()
        else:
            misses = 0
        time.sleep(10)
    return False

def pull(udid, source, dest, log):
    dest.mkdir(parents=True, exist_ok=True)
    for attempt in range(3):
        p = devicectl("device", "copy", "from", "--device", udid, "--domain-type", "appDataContainer", "--domain-identifier", BUNDLE,
                      "--source", source, "--destination", str(dest), timeout=600)
        log.write(f"pull {source} -> {dest}: rc {p.returncode} {p.stderr.strip()[:300]}\n"); log.flush()
        if p.returncode == 0:
            return True
        time.sleep(5)
    return False

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--udid", required=True)
    ap.add_argument("--label", required=True)
    ap.add_argument("--out")
    ap.add_argument("--repeat", type=int, default=3)
    ap.add_argument("--paced", type=float, help="seconds of the on-screen game run with the frame log (no bench)")
    ap.add_argument("--pull-only", action="store_true")
    ap.add_argument("--entities", default="100")
    ap.add_argument("--dots", default="2000,5000,10000,20000,40000,80000")
    ap.add_argument("--dots-per-entity")
    ap.add_argument("--shape", default="ring")
    ap.add_argument("--tier", default="0")
    ap.add_argument("--dot-size", default="0.034")
    ap.add_argument("--res", default="1")
    ap.add_argument("--bloom", default="1")
    ap.add_argument("--phase", default="flow")
    ap.add_argument("--size", default="1170x2532")
    ap.add_argument("--frames")
    ap.add_argument("--tick")
    ap.add_argument("--min-ms", default="1000")
    ap.add_argument("--warm-ms", default="500")
    ap.add_argument("--inflight", default="1")
    ap.add_argument("--seed", default="12345")
    ap.add_argument("--method", default="stateless", help="dot method: stateless | cpu | compute (evaluation 2)")
    ap.add_argument("--threads", help="cpu method: integration worker threads (default all cores)")
    ap.add_argument("--set", action="append", default=[])
    ap.add_argument("--bench-timeout", type=int, default=900, help="seconds one bench launch may run before it counts as hung and is terminated")
    a = ap.parse_args()

    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    out = pathlib.Path(a.out) if a.out else ROOT / "results/bench" / f"{stamp}-{a.label}"
    out.mkdir(parents=True, exist_ok=True)
    scratch = out / ".scratch"; scratch.mkdir(exist_ok=True)
    log = open(out / "sweep.log", "a")
    # device details for env.txt
    j = scratch / "details.json"
    devicectl("device", "info", "details", "--device", a.udid, json_out=j, timeout=120)
    try:
        d = json.loads(j.read_text())["result"]
        hw, dp = d.get("hardwareProperties", {}), d.get("deviceProperties", {})
        env = (f"utc {datetime.datetime.now(datetime.timezone.utc).isoformat()}\n"
               f"device {dp.get('name')} {hw.get('marketingName')} {hw.get('productType')} cpu {hw.get('cpuType', {}).get('name')} "
               f"os {dp.get('osVersionNumber')} build {dp.get('osBuildUpdate')} thinning {hw.get('thinningProductType')}\n"
               f"args {' '.join(sys.argv[1:])}\n")
    except Exception as e:  # noqa: BLE001
        env = f"device details unavailable: {e}\nargs {' '.join(sys.argv[1:])}\n"
    (out / "env.txt").write_text(env); print(env)

    if not a.pull_only:
        if a.paced:
            args = ["--game", "--log-seconds", str(a.paced), "--method", a.method]
            if a.threads: args += ["--threads", a.threads]
            for kv in a.set:
                args += ["--set", kv]
            for r in range(a.repeat):
                print(f"paced run {r + 1}/{a.repeat}: {a.paced} s")
                if not launch(a.udid, args, log):
                    sys.exit("launch failed 3x")
                if not wait_exit(a.udid, scratch, log, max_s=a.paced + 120):
                    terminate(a.udid, scratch, log)
                    sys.exit("app did not exit; terminated it")
        else:
            base = ["--bench", a.label, "--entities", a.entities, "--shape", a.shape, "--tier", a.tier, "--dot-size", a.dot_size,
                    "--res", a.res, "--bloom", a.bloom, "--phase", a.phase, "--size", a.size, "--min-ms", a.min_ms,
                    "--warm-ms", a.warm_ms, "--inflight", a.inflight, "--seed", a.seed, "--method", a.method]
            if a.threads: base += ["--threads", a.threads]
            if a.frames: base += ["--frames", a.frames]
            if a.tick: base += ["--tick", a.tick]
            base += ["--dots-per-entity", a.dots_per_entity] if a.dots_per_entity else ["--dots", a.dots]
            for kv in a.set:
                base += ["--set", kv]
            for r in range(a.repeat):
                args = base + ["--label", f"{a.label}_r{r}"]
                t0 = time.time()
                print(f"[{datetime.datetime.now().strftime('%H:%M:%S')}] repeat {r + 1}/{a.repeat} launching")
                if not launch(a.udid, args, log):
                    sys.exit("launch failed 3x")
                if not wait_exit(a.udid, scratch, log, max_s=a.bench_timeout):
                    terminate(a.udid, scratch, log)
                    sys.exit(f"app did not exit within {a.bench_timeout} s (hung? screen locked or app sent to the background?); terminated it")
                print(f"  finished in {time.time() - t0:.0f} s")
    ok = pull(a.udid, f"Documents/bench/{a.label}", out, log) if not a.paced else True
    ok2 = pull(a.udid, "Documents/logs", out / "logs", log)
    print("pulled" if (ok and ok2) else "pull FAILED (see sweep.log)")
    if not a.paced:
        subprocess.run([sys.executable, str(ROOT / "tools/bench/summarize.py"), str(out)], check=False)
    print(f"results: {out}")

if __name__ == "__main__":
    main()
