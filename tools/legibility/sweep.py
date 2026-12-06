#!/usr/bin/env python3
"""Evaluation 4 sweep: field captures over shape x dots x dot size x scale (steady state) and over time since spawn
(assembly), each scored by score.py right away; the PNGs are deleted after scoring except one example per shape.

  tools/legibility/sweep.py [--out results/legibility/<stamp>] [--quick]

Captures are deterministic renders (no timing), so the Mac need not be quiet. Henchmen: fields of 8 (2 x 4 cells, none
at the centre) at scale 0.6 and 0.9 (the game spawns them at 0.6-0.9); bosses: fields of 2 at scale 2.1. Seeds 1-3
give 24 henchmen (6 bosses) per configuration. Writes steady.csv and assembly.csv (one row per enemy) and env.txt.
"""
import argparse, datetime, os, pathlib, subprocess, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import score

ROOT = pathlib.Path(__file__).resolve().parents[2]
APP = ROOT / "build/dd/Build/Products/Release/ParticleParty.app/Contents/MacOS/ParticleParty"
HENCH = ["ring", "disc", "tri", "square", "diamond", "cross", "dart"]
BOSSES = ["mandala", "crab"]

def capture(png, shape, scale, dots, size, tick, seed, field):
    cmd = [str(APP), "--capture", str(png), "--field", str(field), "--shape", shape, "--scale", str(scale),
           "--dots-per-entity", str(dots), "--tick", str(tick), "--seed", str(seed), "--set", f"dotSize={size}"]
    subprocess.run(cmd, check=True, capture_output=True, timeout=120)

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out")
    ap.add_argument("--quick", action="store_true", help="a few configurations only (tool check)")
    a = ap.parse_args()
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    out = pathlib.Path(a.out) if a.out else ROOT / "results/legibility" / stamp
    caps = out / "captures"; caps.mkdir(parents=True, exist_ok=True)
    ideal_csv = out / "ideal_track.csv"
    with open(ideal_csv, "w") as f:
        subprocess.run([str(ROOT / "build/ideal_track"), "20000"], check=True, stdout=f)
    ideal = score.load_ideal(ideal_csv)
    extent = {k: float(abs(v).max()) for k, v in ideal.items()}
    (out / "env.txt").write_text(f"utc {stamp}\napp {APP} mtime {datetime.datetime.fromtimestamp(os.path.getmtime(APP)).isoformat()}\n"
                                 f"score sigma 0.06 tau 0.35\nargs {' '.join(sys.argv[1:])}\n")
    dots_list = [8, 16, 32, 64, 128, 256, 512, 1024]
    sizes = [0.02, 0.034, 0.06]
    seeds = [1, 2, 3]
    if a.quick:
        dots_list, sizes, seeds = [16, 128], [0.034], [1]
    kept = set()

    def run(rows_file, configs):
        import csv
        w = None
        with open(out / rows_file, "w", newline="") as f:
            for i, (shape, scale, dots, size, tick, seed) in enumerate(configs):
                field = 2 if shape in BOSSES else 8
                png = caps / f"{shape}_s{scale}_d{dots}_z{size}_t{tick}_r{seed}.png"
                capture(png, shape, scale, dots, size, tick, seed, field)
                rows = score.score_capture(str(png), ideal, 0.06, 0.35, extent)
                for r in rows:
                    r.update({"seed": seed, "field": field})
                if rows:
                    if w is None:
                        w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader()
                    w.writerows(rows)
                ex = (rows_file, shape)
                if ex in kept or not (dots == 128 and size == 0.034 and seed == 1):
                    png.unlink(); png.with_suffix(".txt").unlink(missing_ok=True)
                else:
                    kept.add(ex)
                if i % 50 == 0:
                    print(f"{rows_file} {i}/{len(configs)} {shape} scale {scale} dots {dots} size {size} tick {tick}", flush=True)

    steady = [(sh, sc, d, z, 240, r) for sh in HENCH for sc in (0.6, 0.9) for d in dots_list for z in sizes for r in seeds]
    steady += [(sh, 2.1, d, z, 240, r) for sh in BOSSES for d in dots_list for z in sizes for r in seeds]
    run("steady.csv", steady)
    ticks = list(range(0, 241, 12)) if not a.quick else [0, 60, 120, 240]
    asm = [(sh, 0.75, d, 0.034, t, r) for sh in HENCH for d in (64, 128, 256) for t in ticks for r in seeds[:2]]
    asm += [(sh, 2.1, d, 0.034, t, r) for sh in BOSSES for d in (256, 512, 1024) for t in ticks for r in seeds[:2]]
    run("assembly.csv", asm)
    print(f"done: {out}")

if __name__ == "__main__":
    main()
