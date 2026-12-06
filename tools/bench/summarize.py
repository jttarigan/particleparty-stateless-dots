#!/usr/bin/env python3
"""Summarise bench summary.csv files into a Markdown table with a linear cost model per configuration.

  tools/bench/summarize.py results/bench/<dir> [more dirs or summary.csv files] [--out summary.md]

Groups rows by (device, gpu, build, method, threads, phase, shape, entities, dotSize, resScale, size, bloom, inflight), takes the
median over repeats of each statistic, and fits gpu_ms = intercept + slope * dots to the medians of each group
(intercept = fixed cost of the frame: clear, bloom chain, composite; slope in ns per dot), and the same fit to the CPU
encode time (which holds the dot integration for the cpu method).
"""
import argparse, csv, pathlib, statistics, sys

KEY = ["device", "gpu", "build", "method", "threads", "phase", "shape", "entities", "dotSize", "resScale", "width", "height", "bloom", "inflight"]
STATS = ["gpuP50", "gpuP95", "gpuMean", "cpuP50", "simP50", "wallMsPerFrame"]

def load(paths):
    rows = []
    for p in paths:
        p = pathlib.Path(p)
        f = p / "summary.csv" if p.is_dir() else p
        if not f.exists():
            print(f"skip {f}: not found", file=sys.stderr); continue
        with open(f, newline="") as fh:
            rows += list(csv.DictReader(fh))
    return rows

def fit(xs, ys):
    n = len(xs)
    if n < 2:
        return None
    mx, my = sum(xs) / n, sum(ys) / n
    sxx = sum((x - mx) ** 2 for x in xs)
    if sxx == 0:
        return None
    b = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sxx
    a = my - b * mx
    ss_res = sum((y - (a + b * x)) ** 2 for x, y in zip(xs, ys))
    ss_tot = sum((y - my) ** 2 for y in ys)
    r2 = 1 - ss_res / ss_tot if ss_tot > 0 else 1.0
    return a, b, r2

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("paths", nargs="+")
    ap.add_argument("--out", help="Markdown file (default <first dir>/summary.md)")
    a = ap.parse_args()
    rows = load(a.paths)
    if not rows:
        sys.exit("no rows")
    groups = {}
    for r in rows:
        k = tuple(r.get(c, "") for c in KEY)   # older rows have no threads column
        groups.setdefault(k, {}).setdefault(int(r["dots"]), []).append(r)
    out = []
    out.append(f"# Bench summary ({len(rows)} runs)\n")
    out.append("gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);")
    out.append("wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.\n")
    fits = []
    for k, byDots in sorted(groups.items()):
        meta = dict(zip(KEY, k))
        out.append(f"## {meta['device']} / {meta['gpu']} / {meta['build']} / {meta['method']}{' x' + meta['threads'] + ' threads' if meta['method'] == 'cpu' else ''} / phase {meta['phase']} / {meta['shape']} x{meta['entities']} / dotSize {meta['dotSize']} / res {meta['resScale']} @ {meta['width']}x{meta['height']} / bloom {meta['bloom']} / inflight {meta['inflight']}\n")
        out.append("| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |")
        out.append("|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
        xs, ys, cs = [], [], []
        for dots in sorted(byDots):
            rs = byDots[dots]
            med = {s: statistics.median(float(r[s]) for r in rs) for s in STATS}
            p50s = [float(r["gpuP50"]) for r in rs]
            spread = max(p50s) - min(p50s)
            xs.append(dots); ys.append(med["gpuP50"]); cs.append(med["cpuP50"])
            out.append(f"| {dots} | {len(rs)} | {med['gpuP50']:.3f} | {med['gpuP95']:.3f} | {spread:.3f} | {med['cpuP50']:.3f} | {med['simP50']:.3f} | {med['wallMsPerFrame']:.3f} | {med['gpuP50'] * 1e6 / dots:.1f} |")
        f = fit(xs, ys)
        if f:
            a0, b, r2 = f
            fc = fit(xs, cs) or (0.0, 0.0, 1.0)
            fits.append((meta, a0, b, r2, xs, fc))
            out.append(f"\nfit: gpu p50 = {a0:.3f} ms + {b * 1e6:.2f} ns/dot x dots (R^2 {r2:.3f}); dots for a 16.7 ms frame alone: {int((16.67 - a0) / b) if b > 0 else 'n/a'}, for 8 ms (half budget): {int((8 - a0) / b) if b > 0 else 'n/a'}")
            out.append(f"cpu fit: cpu p50 = {fc[0]:.3f} ms + {fc[1] * 1e6:.2f} ns/dot x dots (R^2 {fc[2]:.3f})\n")
        else:
            out.append("")
    if fits:
        out.append("## Cost model per configuration\n")
        out.append("| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |")
        out.append("|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
        for meta, a0, b, r2, xs, fc in fits:
            out.append(f"| {meta['device']} | {meta['gpu']} | {meta['method'] or 'stateless'} | {meta['threads']} | {meta['phase']} | {meta['shape']} | {meta['dotSize']} | {meta['resScale']} | {meta['bloom']} | {a0:.3f} | {b * 1e6:.2f} | {r2:.3f} | {int((8 - a0) / b) if b > 0 else 'n/a'} | {fc[0]:.3f} | {fc[1] * 1e6:.2f} |")
    text = "\n".join(out) + "\n"
    first = pathlib.Path(a.paths[0])
    dest = pathlib.Path(a.out) if a.out else (first if first.is_dir() else first.parent) / "summary.md"
    dest.write_text(text)
    print(text)
    print(f"written {dest}")

if __name__ == "__main__":
    main()
