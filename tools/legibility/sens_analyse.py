#!/usr/bin/env python3
"""Evaluation 4 robustness tables from tools/legibility/sensitivity.py.

  tools/legibility/sens_analyse.py results/legibility/<stamp>-sens [--ref results/legibility/<sweep>] [--out docs/data/eval4_sensitivity.md]

Legible = recognised >= 0.9 and IoU >= 0.6 (analyse.py's criterion), at sigma 0.06 and tau 0.35 unless a column says
otherwise. "Fewest dots" is the first of 8-1024 (doubling) that meets the criterion, so one step is a factor of 2.
--ref: the full sweep the subset repeats; its stateless rows at dot size 0.034 must score the same (determinism check).
"""
import argparse, collections, csv, math, pathlib, statistics

DEF_S, DEF_T, REC, IOU = 0.06, 0.35, 0.9, 0.6

def load(p):
    with open(p, newline="") as f:
        return list(csv.DictReader(f))

def fewest(g, key, ok):
    """g: (key..., dots) -> rows; first dot count whose rows satisfy ok."""
    ds = sorted(k[-1] for k in g if k[:-1] == key)
    return next((d for d in ds if ok(g[key + (d,)])), None)

def mean(rs, k):
    return statistics.mean(float(r[k]) for r in rs)

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dir")
    ap.add_argument("--ref")
    ap.add_argument("--out")
    a = ap.parse_args()
    d = pathlib.Path(a.dir)
    st, asm = load(d / "steady.csv"), load(d / "assembly.csv")
    out = ["# Evaluation 4: sensitivity of the legibility scores\n",
           f"Source: `{d}` (`tools/legibility/sensitivity.py`, dot size 0.034, steady state at tick 240, seeds 1-3; "
           f"tables by `tools/legibility/sens_analyse.py`). Legible = recognised >= {REC} and IoU >= {IOU}; defaults "
           f"sigma {DEF_S} x scale, tau {DEF_T}. Fewest dots: first of 8, 16, ..., 1024 that meets the criterion "
           "(one step = 2x dots); '>1024' = never.\n"]

    if a.ref:
        ref = {(r["capture"].replace("_z0.034", ""), r["entity"]): float(r["iou"]) for r in load(pathlib.Path(a.ref) / "steady.csv")
               if r["dotSize"] == "0.034"}
        diffs = [abs(float(r["iou"]) - ref[(r["capture"].replace("stateless_", ""), r["entity"])]) for r in st
                 if r["method"] == "stateless" and float(r["sigma"]) == DEF_S and (r["capture"].replace("stateless_", ""), r["entity"]) in ref]
        out += [f"Determinism: {len(diffs)} stateless enemies also in `{a.ref}`; largest IoU difference {max(diffs):.2e}.\n"]

    # stateless: per (sigma, shape, scale, dots)
    g = collections.defaultdict(list)
    for r in st:
        if r["method"] == "stateless":
            g[(float(r["sigma"]), r["shape"], float(r["scale"]), int(r["dots"]))].append(r)
    combos = sorted({k[1:3] for k in g})
    fmt = lambda x: str(x) if x else ">1024"
    rec_ok = lambda rs: mean(rs, "recognised") >= REC
    leg = lambda tcol, thr: (lambda rs: mean(rs, "recognised") >= REC and mean(rs, tcol) >= thr)
    sig = sorted({k[0] for k in g})
    out += ["## Fewest dots recognised, by blur width\n",
            "Recognition depends on sigma only (the matcher correlates blurred images; tau is not used).\n",
            "| shape | scale | " + " | ".join(f"sigma {s}" for s in sig) + " |", "|---|---:|" + "---:|" * len(sig)]
    for c in combos:
        out.append(f"| {c[0]} | {c[1]} | " + " | ".join(fmt(fewest(g, (s,) + c, rec_ok)) for s in sig) + " |")

    cols = [("default", DEF_S, "iou", IOU)] + [(f"sigma {s}", s, "iou", IOU) for s in sig if s != DEF_S] + \
           [(f"tau {t}", DEF_S, f"iou_tau{t}", IOU) for t in (0.25, 0.5)] + [(f"IoU >= {t}", DEF_S, "iou", t) for t in (0.5, 0.7)]
    out += ["", "## Fewest dots legible, one choice changed at a time\n",
            "| shape | scale | " + " | ".join(c[0] for c in cols) + " |", "|---|---:|" + "---:|" * len(cols)]
    steps = collections.defaultdict(list)
    for c in combos:
        vals = [fewest(g, (s,) + c, leg(tc, thr)) for _, s, tc, thr in cols]
        out.append(f"| {c[0]} | {c[1]} | " + " | ".join(fmt(v) for v in vals) + " |")
        for (name, *_), v in zip(cols[1:], vals[1:]):
            if vals[0] and v:
                steps[name].append(round(math.log2(v / vals[0])))
            else:
                steps[name].append(None)
    out += ["", "Shift of the legible minimum from the default, in doubling steps (shapes x scales):\n",
            "| change | -2 or less | -1 | 0 | +1 | +2 or more | never legible |", "|---|---:|---:|---:|---:|---:|---:|"]
    for name, v in steps.items():
        n = lambda f: sum(1 for x in v if x is not None and f(x))
        out.append(f"| {name} | {n(lambda x: x <= -2)} | {n(lambda x: x == -1)} | {n(lambda x: x == 0)} | {n(lambda x: x == 1)} | "
                   f"{n(lambda x: x >= 2)} | {sum(1 for x in v if x is None)} |")

    # time to recognised, stateless, by sigma
    ga = collections.defaultdict(list)
    for r in asm:
        ga[(r["method"], float(r["sigma"]), r["shape"], float(r["time"]))].append(r)
    def ttr(m, s, sh):
        ts = sorted(k[3] for k in ga if k[:3] == (m, s, sh))
        return next((t for t in ts if mean(ga[(m, s, sh, t)], "recognised") >= REC), None)
    shapes = sorted({k[2] for k in ga})
    sa = sorted({k[1] for k in ga if k[0] == "stateless"})
    out += ["", "## Time to recognised after spawn (s), by blur width\n",
            "Henchmen 128 dots at scale 0.75, bosses 512 dots at 2.1; first capture (every 0.2 s) with recognised >= 0.9.\n",
            "| shape | " + " | ".join(f"sigma {s}" for s in sa) + " |", "|---|" + "---:|" * len(sa)]
    for sh in shapes:
        out.append(f"| {sh} | " + " | ".join(f"{t:.1f}" if (t := ttr('stateless', s, sh)) is not None else ">4" for s in sa) + " |")

    # methods at the defaults
    gm = collections.defaultdict(list)
    for r in st:
        if float(r["sigma"]) == DEF_S:
            gm[(r["method"], r["shape"], float(r["scale"]), int(r["dots"]))].append(r)
    methods = [m for m in ("stateless", "cpu", "compute") if any(k[0] == m for k in gm)]
    out += ["", "## Methods at the defaults\n",
            "Same scenes and seeds; the baselines integrate a spring toward the same track point (evaluation 2).\n",
            "| shape | scale | " + " | ".join(f"{m}: recognised / legible" for m in methods) + " | " +
            " | ".join(f"{m}: IoU at 128" for m in methods) + " |", "|---|---:|" + "---:|" * (2 * len(methods))]
    for c in combos:
        a1 = [f"{fmt(fewest(gm, (m,) + c, rec_ok))} / {fmt(fewest(gm, (m,) + c, leg('iou', IOU)))}" for m in methods]
        a2 = [f"{mean(gm[(m,) + c + (128,)], 'iou'):.3f}" if (m,) + c + (128,) in gm else "-" for m in methods]
        out.append(f"| {c[0]} | {c[1]} | " + " | ".join(a1 + a2) + " |")
    out += ["", "| shape | " + " | ".join(f"{m}: time to recognised (s)" for m in methods) + " |", "|---|" + "---:|" * len(methods)]
    for sh in shapes:
        out.append(f"| {sh} | " + " | ".join(f"{t:.1f}" if (t := ttr(m, DEF_S, sh)) is not None else ">4" for m in methods) + " |")

    text = "\n".join(out) + "\n"
    if a.out:
        pathlib.Path(a.out).write_text(text); print(f"written {a.out}")
    else:
        print(text)

if __name__ == "__main__":
    main()
