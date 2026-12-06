#!/usr/bin/env python3
"""Evaluation 4 tables from a legibility sweep (tools/legibility/sweep.py).

  tools/legibility/analyse.py results/legibility/<stamp> [--out docs/data/eval4_legibility.md] [--ns-per-dot 86.9]

steady.csv: mean IoU, coverage and recognition rate per (shape, scale, dot size, dots), and per (shape, scale, dot
size) the fewest dots that reach recognition >= 0.9 and IoU >= 0.6 ("legible"), with the GPU cost of those dots from
the evaluation 1 slope (`--ns-per-dot`, iPhone 12 default look). assembly.csv: per (shape, dots) the first time after
spawn at which recognition >= 0.9 (time-to-legible; the spawn telegraph the player gets).
"""
import argparse, collections, csv, pathlib, statistics

def load(p):
    with open(p, newline="") as f:
        return list(csv.DictReader(f))

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dir")
    ap.add_argument("--out")
    ap.add_argument("--ns-per-dot", type=float, default=86.9)
    ap.add_argument("--rec", type=float, default=0.9)
    ap.add_argument("--iou", type=float, default=0.6)
    a = ap.parse_args()
    d = pathlib.Path(a.dir)
    out = [f"# Evaluation 4: legibility versus cost\n", f"Source: `{d}` (field captures, default look, stateless method; scores by "
           "`tools/legibility/score.py`, blur 0.06 x scale, threshold 0.35). Recognition = a template matcher that knows "
           "position and scale but not rotation, within the size class. Means over all enemies of a configuration.\n"]
    st = load(d / "steady.csv")
    g = collections.defaultdict(list)
    for r in st:
        g[(r["shape"], float(r["scale"]), float(r["dotSize"]), int(r["dots"]))].append(r)
    m = lambda rs, k: statistics.mean(float(r[k]) for r in rs)
    keys = sorted(g)
    out += ["## Steady state (4 s after spawn)\n",
            "| shape | scale | dot size | dots | n | IoU | coverage | recognised |", "|---|---:|---:|---:|---:|---:|---:|---:|"]
    for k in keys:
        rs = g[k]
        out.append(f"| {k[0]} | {k[1]} | {k[2]} | {k[3]} | {len(rs)} | {m(rs,'iou'):.3f} | {m(rs,'coverage'):.3f} | {m(rs,'recognised'):.2f} |")
    out += ["", f"## Fewest dots that are legible (recognised >= {a.rec}, IoU >= {a.iou})\n",
            f"GPU cost per enemy = dots x {a.ns_per_dot} ns (evaluation 1 slope, iPhone 12).\n",
            "| shape | scale | dot size | dots: recognised | dots: legible | GPU us per enemy |", "|---|---:|---:|---:|---:|---:|"]
    combos = sorted({k[:3] for k in keys})
    for c in combos:
        ds = sorted(k[3] for k in keys if k[:3] == c)
        rec = next((x for x in ds if m(g[c + (x,)], "recognised") >= a.rec), None)
        leg = next((x for x in ds if m(g[c + (x,)], "recognised") >= a.rec and m(g[c + (x,)], "iou") >= a.iou), None)
        cost = f"{leg * a.ns_per_dot / 1000:.1f}" if leg else "-"
        out.append(f"| {c[0]} | {c[1]} | {c[2]} | {rec or '>max'} | {leg or '>max'} | {cost} |")
    asm = load(d / "assembly.csv")
    g2 = collections.defaultdict(list)
    for r in asm:
        g2[(r["shape"], int(r["dots"]), float(r["time"]))].append(r)
    out += ["", f"## Time to legible after spawn (recognised >= {a.rec}), dot size 0.034\n",
            "| shape | scale | dots | time to recognised (s) | IoU at 1 s | IoU at 2 s | IoU at 4 s |", "|---|---:|---:|---:|---:|---:|---:|"]
    for sh, dots in sorted({k[:2] for k in g2}):
        ts = sorted(k[2] for k in g2 if k[:2] == (sh, dots))
        ttl = next((t for t in ts if m(g2[(sh, dots, t)], "recognised") >= a.rec), None)
        near = lambda x: m(g2[(sh, dots, min(ts, key=lambda t: abs(t - x)))], "iou")
        scale = g2[(sh, dots, ts[0])][0]["scale"]
        out.append(f"| {sh} | {float(scale)} | {dots} | {ttl if ttl is not None else '>4'} | {near(1):.3f} | {near(2):.3f} | {near(4):.3f} |")
    text = "\n".join(out) + "\n"
    if a.out:
        pathlib.Path(a.out).write_text(text); print(f"written {a.out}")
    else:
        print(text)

if __name__ == "__main__":
    main()
