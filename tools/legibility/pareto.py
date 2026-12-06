#!/usr/bin/env python3
"""Evaluation 4 Pareto: legibility (eval 4 sweep) against GPU cost per enemy (eval 1 sweeps), per device.

  tools/legibility/pareto.py [--out docs/data/eval4_pareto.md]

Cost per enemy = dots x the device's marginal GPU cost per dot at the game's load (2k-20k dots in the frame; the game
runs ~2k), fitted to the eval 1 flow sweep (stateless, ring, res 1, bloom on: the game's look) per dot size. The A12X
is non-linear above 20k (DVFS), so a whole-range fit would understate it. Henchmen are costed at the ring slope (all
henchmen share the dot model; only the path differs). The mandala adds the extra per-dot cost its boss bench shows
over the ring at 20k dots (101 overlapping bosses: an upper bound for one boss on screen); the crab has no bench and
gets the ring slope (a lower bound).
Legible = recognised >= 0.9 and IoU >= 0.6 (eval 4 defaults). For each (device, shape, scale) the table gives the
cheapest legible (dot size, dots) and the game's own configuration (dot size 0.034, 220 dots per unit of scale x the
shape's weight) for comparison. The Pareto front over (cost, IoU) goes to a CSV for the figure.
"""
import argparse, collections, csv, pathlib, statistics

ROOT = pathlib.Path(__file__).resolve().parents[2]
BENCH = ROOT / "results/bench"
STEADY = ROOT / "results/legibility/20261026T022425Z/steady.csv"
# device -> (label, eval 1 flow sweep, eval 2 ring flow at 0.034, eval 2 mandala boss)
DEVICES = {
    "m5": ("MacBook Air M5", "20261031T174248Z-m5-e1-flow", "20261025T001206Z-m5-e2-flow-stateless",
           "20261025T001633Z-m5-e2-boss-stateless"),
    "ip12": ("iPhone 12 (A14)", "20261022T080733Z-ip12-flow", "20261027T171622Z-ip12-e2-flow-stateless",
             "20261027T173002Z-ip12-e2-boss-stateless"),
    "ipmini6": ("iPad mini 6 (A15)", "20261028T112330Z-ipmini6-flow", "20261028T113302Z-ipmini6-e2-flow-stateless",
                "20261028T114559Z-ipmini6-e2-boss-stateless"),
    "ippro3": ("iPad Pro 3rd gen (A12X)", "20261027T230711Z-ippro3-flow", "20261027T231741Z-ippro3-e2-flow-stateless",
               "20261027T233051Z-ippro3-e2-boss-stateless"),
}
SIZES = ["0.02", "0.034", "0.06"]
REC, IOU, MAXDOTS = 0.9, 0.6, 20001
GAME_SIZE, PER_UNIT = "0.034", 220
WEIGHT = {"mandala": 2.0, "crab": 2.0}
ORDER = ["ring", "disc", "tri", "square", "diamond", "cross", "dart", "mandala", "crab"]

def medians(d, shape="ring", res="1", bloom="1"):
    g = collections.defaultdict(list)
    with open(BENCH / d / "summary.csv", newline="") as f:
        for r in csv.DictReader(f):
            if r["shape"] == shape and r["resScale"] == res and r["bloom"] == bloom:
                g[(r["dotSize"], int(r["dots"]))].append(float(r["gpuP50"]))
    return {k: statistics.median(v) for k, v in g.items()}

def slope(pts):
    xs, ys = zip(*pts)
    mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
    return sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)

def costs():
    """ns per dot per (device, dot size) at the game's load, and the mandala's extra ns per dot."""
    out = {}
    for dev, (_, flow, e2, boss) in DEVICES.items():
        m = medians(flow)
        ns = {z: 1e6 * slope([(n, t) for (s, n), t in m.items() if s == z and n <= MAXDOTS]) for z in SIZES}
        ring, mand = medians(e2), medians(boss, shape="mandala")
        extra = 1e6 * (mand[(GAME_SIZE, 20001)] - ring[(GAME_SIZE, 20001)]) / 20001
        quiet = 1e6 * slope([(n, t) for (s, n), t in ring.items() if s == GAME_SIZE and n <= MAXDOTS])
        out[dev] = {"ns": ns, "mandala_extra": extra, "quiet_034": quiet}
    return out

def legibility():
    g = collections.defaultdict(list)
    with open(STEADY, newline="") as f:
        for r in csv.DictReader(f):
            g[(r["shape"], r["scale"], r["dotSize"], int(r["dots"]))].append((float(r["iou"]), float(r["recognised"])))
    return {k: (statistics.fmean(i for i, _ in v), statistics.fmean(c for _, c in v)) for k, v in g.items()}

def us(dev, c, shape, size, dots):
    ns = c[dev]["ns"][size] + (c[dev]["mandala_extra"] if shape == "mandala" else 0.0)
    return dots * ns / 1000

def interp(leg, shape, scale, size, dots):
    """IoU and recognition at a dot count between the sweep's doublings (log-linear)."""
    ds = sorted(d for (s, sc, z, d) in leg if (s, sc, z) == (shape, scale, size))
    lo = max((d for d in ds if d <= dots), default=ds[0]); hi = min((d for d in ds if d >= dots), default=ds[-1])
    a, b = leg[(shape, scale, size, lo)], leg[(shape, scale, size, hi)]
    if lo == hi:
        return a
    import math
    t = (math.log(dots) - math.log(lo)) / (math.log(hi) - math.log(lo))
    return tuple(x + t * (y - x) for x, y in zip(a, b))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(ROOT / "docs/data/eval4_pareto.md"))
    ap.add_argument("--csv", default=str(ROOT / "docs/data/eval4_pareto.csv"))
    a = ap.parse_args()
    c, leg = costs(), legibility()
    configs = sorted({(s, sc) for (s, sc, _, _) in leg}, key=lambda k: (ORDER.index(k[0]), float(k[1])))
    L = ["# Evaluation 4: legibility versus cost per device (Pareto)\n",
         f"Generated by `tools/legibility/pareto.py`. Legibility: `{STEADY.relative_to(ROOT)}` (stateless, steady state). "
         f"Cost: marginal GPU ns per dot at the game's load (fit over 2k-20k dots, stateless ring, res 1, bloom on), "
         f"per dot size, from each device's eval 1 flow sweep. Legible = recognised >= {REC} and IoU >= {IOU}.\n",
         "## Marginal GPU cost per dot (ns) at 2k-20k dots\n",
         "| device | dot 0.02 | dot 0.034 | dot 0.06 | 0.034, eval 2 sweep | mandala extra (upper bound) |",
         "|---|---:|---:|---:|---:|---:|"]
    for dev, (name, *_) in DEVICES.items():
        n = c[dev]["ns"]
        L.append(f"| {name} | {n['0.02']:.1f} | {n['0.034']:.1f} | {n['0.06']:.1f} | {c[dev]['quiet_034']:.1f} | "
                 f"+{c[dev]['mandala_extra']:.1f} |")
    L += ["", "The M5 column comes from the quiet eval 1 re-run (11-01, 40 W, battery current zero); its 0.034 slope agrees with "
          "the quiet eval 2 sweep next to it. Mandala extra: (boss bench - ring bench) / dots at 20k, 101 overlapping bosses.", "",
          "## Cheapest legible configuration per device (GPU us per enemy)\n",
          "Each cell: dot size / dots / us. 'game' = the game's own configuration (dot size 0.034) with its IoU and cost.\n",
          "| shape | scale | game dots | game IoU | " + " | ".join(f"{DEVICES[d][0]}: cheapest | game" for d in DEVICES) + " |",
          "|---|---:|---:|---:|" + "---:|---:|" * len(DEVICES)]
    rows = []
    for shape, scale in configs:
        pts = [(z, d) + leg[(shape, scale, z, d)] for (s, sc, z, d) in leg if (s, sc) == (shape, scale)]
        gdots = round(PER_UNIT * WEIGHT.get(shape, 1.0) * float(scale))
        giou, grec = interp(leg, shape, scale, GAME_SIZE, gdots)
        cells = []
        for dev in DEVICES:
            costed = sorted(((us(dev, c, shape, z, d), z, d, i, r) for z, d, i, r in pts))
            best = next((p for p in costed if p[4] >= REC and p[3] >= IOU), None)
            game = us(dev, c, shape, GAME_SIZE, gdots)
            cells.append(f"{best[1]} / {best[2]} / {best[0]:.2f}" if best else "none")
            cells.append(f"{game:.2f}")
            front, top = [], -1.0
            for p in costed:                         # cheapest first; keep each point that raises the best IoU so far
                if p[3] > top:
                    front.append(p); top = p[3]
            for p in costed:
                rows.append({"device": dev, "shape": shape, "scale": scale, "dotSize": p[1], "dots": p[2],
                             "us_per_enemy": round(p[0], 4), "iou": round(p[3], 4), "recognised": round(p[4], 3),
                             "legible": int(p[4] >= REC and p[3] >= IOU), "pareto": int(p in front),
                             "cheapest_legible": int(p == best)})
        L.append(f"| {shape} | {scale} | {gdots} | {giou:.2f}{'' if grec >= REC and giou >= IOU else ' (not legible)'} | "
                 + " | ".join(cells) + " |")
    L += ["", "Game IoU is interpolated log-linearly between the sweep's doublings; the cheapest legible configuration uses "
          "only measured dot counts (8-1024 by doublings), so it can sit up to one doubling above the true minimum.", "",
          "## Enemies per millisecond of GPU (henchmen at the cheapest legible configuration vs the game's)\n",
          "| device | scale | cheapest legible: enemies per ms (worst henchman) | game: enemies per ms |", "|---|---:|---:|---:|"]
    for dev, (name, *_) in DEVICES.items():
        for scale in ("0.6", "0.9"):
            hs = [r for r in rows if r["device"] == dev and r["scale"] == scale and r["shape"] not in WEIGHT]
            worst = max(r["us_per_enemy"] for r in hs if r["cheapest_legible"])
            game = us(dev, c, "ring", GAME_SIZE, round(PER_UNIT * float(scale)))
            L.append(f"| {name} | {scale} | {1000 / worst:.0f} | {1000 / game:.0f} |")
    pathlib.Path(a.out).write_text("\n".join(L) + "\n")
    with open(a.csv, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
    print(f"wrote {a.out} and {a.csv} ({len(rows)} rows)")

if __name__ == "__main__":
    main()
