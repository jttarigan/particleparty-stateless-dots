#!/usr/bin/env python3
"""Evaluation 2: put the dot methods side by side per scene.

  tools/bench/compare_methods.py results/bench/<stamp>-ip12-e2-* [--out docs/data/eval2_ip12.md]

Reads summary.csv from every directory, takes the median over repeats per (device, phase, shape, dot size, resolution, bloom, dots,
method+threads), and writes one row per scene and dot count: GPU p50, CPU p50 (encode + the cpu method's integration)
and wall ms per frame for each method, the baselines' GPU and CPU as a ratio of the stateless method's, and the memory
and per-frame upload each method needs. Paced on-screen runs (frame logs) are not read here.
"""
import argparse, csv, pathlib, statistics, sys

def mkey(r):
    m = r.get("method") or "stateless"
    return f"cpu x{r.get('threads')}" if m == "cpu" else m

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("paths", nargs="+")
    ap.add_argument("--out")
    a = ap.parse_args()
    rows = []
    for p in a.paths:
        f = pathlib.Path(p) / "summary.csv"
        if f.exists():
            rows += list(csv.DictReader(open(f, newline="")))
    if not rows:
        sys.exit("no rows")
    cells, methods = {}, []
    for r in rows:
        scene = (r["device"], r["phase"], r["shape"], r["tier"], r["dotSize"], r["resScale"], r["bloom"], int(r["dots"]))
        m = mkey(r)
        if m not in methods:
            methods.append(m)
        cells.setdefault(scene, {}).setdefault(m, []).append(r)
    order = {"stateless": 0, "compute": 1}
    methods.sort(key=lambda m: (order.get(m, 2), -int(m.split("x")[-1]) if m.startswith("cpu x") else 0))
    med = lambda rs, s: statistics.median(float(x[s]) for x in rs)
    out = ["# Evaluation 2: dot methods side by side\n",
           "GPU = isolated GPU ms per frame (p50), CPU = CPU encode ms per frame (p50; for cpu it includes the dot",
           "integration), wall = ms per frame including synchronisation. Medians over repeats. x = ratio to stateless.\n"]
    head = "| device | phase | shape | dot size | res | bloom | dots | " + " | ".join(f"{m} GPU | {m} CPU | {m} wall" for m in methods) + " | " + \
           " | ".join(f"{m} GPU x | {m} CPU x" for m in methods if m != "stateless") + " |"
    out += [head, "|" + "---|" * (7 + 3 * len(methods) + 2 * (len(methods) - 1))]
    for scene in sorted(cells):
        c = cells[scene]
        dev, phase, shape, tier, size, res, bloom, dots = scene
        line = f"| {dev} | {phase} | {shape}{'' if tier == '0' else ' t' + tier} | {size} | {res} | {bloom} | {dots} | "
        vals = []
        for m in methods:
            rs = c.get(m)
            vals.append(" | ".join(f"{med(rs, s):.3f}" for s in ("gpuP50", "cpuP50", "wallMsPerFrame")) if rs else " - | - | - ")
        line += " | ".join(vals) + " | "
        base = c.get("stateless")
        rat = []
        for m in methods:
            if m == "stateless":
                continue
            rs = c.get(m)
            if rs and base:
                rat.append(f"{med(rs, 'gpuP50') / med(base, 'gpuP50'):.2f} | {med(rs, 'cpuP50') / med(base, 'cpuP50'):.2f}")
            else:
                rat.append("- | -")
        out.append(line + " | ".join(rat) + " |")
    out.append("\n## Memory and upload per frame\n")
    out.append("| method | dots | dot state bytes | upload bytes/frame |")
    out.append("|---|---:|---:|---:|")
    seen = set()
    for r in sorted(rows, key=lambda r: (mkey(r), int(r["dots"]))):
        k = (mkey(r), r["dots"], r.get("stateBytes"), r.get("uploadBytes"))
        if k in seen or r["phase"] != "flow" or r["shape"] != "ring":
            continue
        seen.add(k)
        out.append(f"| {k[0]} | {k[1]} | {k[2]} | {k[3]} |")
    text = "\n".join(out) + "\n"
    if a.out:
        pathlib.Path(a.out).write_text(text)
    print(text)

if __name__ == "__main__":
    main()
