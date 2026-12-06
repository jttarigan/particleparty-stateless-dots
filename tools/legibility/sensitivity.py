#!/usr/bin/env python3
"""Evaluation 4 robustness: re-capture a subset of sweep.py's grid for all three methods and score it under several
blur widths (sigma) and mask thresholds (tau), so the legibility thresholds can be reported with their sensitivity.

  tools/legibility/sensitivity.py [--out results/legibility/<stamp>-sens] [--jobs 4] [--quick]

Subset: dot size 0.034 only; steady state (tick 240) for every shape at scale 0.6/0.9 (bosses 2.1), 8-1024 dots,
seeds 1-3; assembly (ticks 0-240 every 12) at 128 dots (scale 0.75; bosses 512 dots at 2.1), seeds 1-2. The stateless
method is scored at sigma 0.03/0.045/0.06/0.09/0.12, the cpu and compute baselines at 0.06; every score carries IoU at
tau 0.25/0.35/0.5 (column iou = tau 0.35). PNGs are deleted after scoring except one example per method and shape.
Writes steady.csv and assembly.csv (one row per enemy and sigma) and env.txt; tables by sens_analyse.py.
"""
import argparse, concurrent.futures as cf, csv, datetime, os, pathlib, subprocess, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import score
from sweep import APP, BOSSES, HENCH, ROOT

SIGMAS = [0.03, 0.045, 0.06, 0.09, 0.12]
TAUS = [0.25, 0.35, 0.5]
METHODS = ["stateless", "cpu", "compute"]
SIZE = 0.034

def job(c, caps, ideal, extent):
    method, shape, scale, dots, tick, seed = c
    field = 2 if shape in BOSSES else 8
    png = caps / f"{method}_{shape}_s{scale}_d{dots}_t{tick}_r{seed}.png"
    cmd = [str(APP), "--capture", str(png), "--field", str(field), "--shape", shape, "--scale", str(scale),
           "--dots-per-entity", str(dots), "--tick", str(tick), "--seed", str(seed), "--method", method,
           "--set", f"dotSize={SIZE}"]
    subprocess.run(cmd, check=True, capture_output=True, timeout=180)
    rows = []
    for sg in (SIGMAS if method == "stateless" else [0.06]):
        for r in score.score_capture(str(png), ideal, sg, 0.35, extent, TAUS):
            r.update({"sigma": sg, "seed": seed, "field": field})
            rows.append(r)
    keep = seed == 1 and tick == 240 and dots == (512 if shape in BOSSES else 128) and scale != 0.6
    if not keep:
        png.unlink(); png.with_suffix(".txt").unlink(missing_ok=True)
    return rows

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--quick", action="store_true", help="a few configurations only (tool check)")
    a = ap.parse_args()
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    out = pathlib.Path(a.out) if a.out else ROOT / "results/legibility" / f"{stamp}-sens"
    caps = out / "captures"; caps.mkdir(parents=True, exist_ok=True)
    ideal_csv = out / "ideal_track.csv"
    with open(ideal_csv, "w") as f:
        subprocess.run([str(ROOT / "build/ideal_track"), "20000"], check=True, stdout=f)
    ideal = score.load_ideal(ideal_csv)
    extent = {k: float(abs(v).max()) for k, v in ideal.items()}
    (out / "env.txt").write_text(f"utc {stamp}\napp {APP} mtime {datetime.datetime.fromtimestamp(os.path.getmtime(APP)).isoformat()}\n"
                                 f"dotSize {SIZE} sigmas {SIGMAS} taus {TAUS} methods {METHODS}\nargs {' '.join(sys.argv[1:])}\n")
    dots_list = [8, 16, 32, 64, 128, 256, 512, 1024]
    seeds, ticks, methods = [1, 2, 3], list(range(0, 241, 12)), METHODS
    if a.quick:
        dots_list, seeds, ticks = [16, 128], [1], [0, 120, 240]
    steady = [(m, sh, sc, d, 240, r) for m in methods for sh in HENCH for sc in (0.6, 0.9) for d in dots_list for r in seeds]
    steady += [(m, sh, 2.1, d, 240, r) for m in methods for sh in BOSSES for d in dots_list for r in seeds]
    asm = [(m, sh, 0.75, 128, t, r) for m in methods for sh in HENCH for t in ticks for r in seeds[:2]]
    asm += [(m, sh, 2.1, 512, t, r) for m in methods for sh in BOSSES for t in ticks for r in seeds[:2]]
    with cf.ProcessPoolExecutor(a.jobs) as ex:
        for name, configs in (("steady.csv", steady), ("assembly.csv", asm)):
            futs = [ex.submit(job, c, caps, ideal, extent) for c in configs]
            rows = []
            for i, fu in enumerate(futs):
                rows += fu.result()
                if i % 100 == 0:
                    print(f"{name} {i}/{len(configs)}", flush=True)
            with open(out / name, "w", newline="") as f:
                w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)
    print(f"done: {out}")

if __name__ == "__main__":
    main()
