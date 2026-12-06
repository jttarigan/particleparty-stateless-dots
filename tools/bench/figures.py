#!/usr/bin/env python3
"""Evaluation 1 and 2 figures (PDF for the manuscript, PNG to look at) from bench summaries.

  tools/bench/figures.py [--e1 results/bench/*-ip12-flow] [--e2 PATTERN ...] [--out docs/figures]

fig_eval1_cost:     isolated GPU ms per frame (p50, median of repeats) against total dots, flow phase, rings, bloom on;
                    one panel per resolution scale, one line per dot size; dashed = half a 60 Hz frame.
fig_eval2_methods:  GPU and CPU ms per frame against total dots for each method (flow, rings, dot size 0.034, full
                    resolution, bloom on), one row per device (one --e2 pattern each); CPU = encode plus, for cpu, the
                    dot integration.
Each figure also gets an Excel workbook (same name, .xlsx): the plotted medians plus native Excel charts, so the
charts can be remade by hand (LAB.md, paper finishing).
Same look as tools/legibility/figures.py (categorical slots 1-4, distinct markers, recessive axes).
"""
import argparse, collections, csv, glob, pathlib, statistics
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from xlsx_book import book

SERIES = ["#2a78d6", "#eb6834", "#1baf7a", "#eda100"]  # slots 1-4: valid on the adjacent pairlist (lines)
MARKERS = ["o", "s", "^", "D"]
INK, MUTED, GRID = "#0b0b0b", "#52514e", "#e4e3df"
MODEL = {"Mac17,4 (arm64)": "MacBook Air 15 (M5)", "iPhone13,2": "iPhone 12 (A14)", "iPad8,5": "iPad Pro 12.9 3rd gen (A12X)",
         "iPad14,1": "iPad mini 6 (A15)", "iPhone18,2": "iPhone 17 Pro Max (A19 Pro)"}
model = lambda r: MODEL.get(r["device"], r["device"])

def rows(pattern):
    out = []
    for d in sorted(glob.glob(pattern)):
        f = pathlib.Path(d) / "summary.csv"
        if f.exists():
            out += list(csv.DictReader(open(f, newline="")))
    if not out:
        raise SystemExit(f"no summaries under {pattern}")
    return out

def style(ax):
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    for s in ("left", "bottom"):
        ax.spines[s].set_color(MUTED); ax.spines[s].set_linewidth(0.6)
    ax.tick_params(colors=MUTED, labelsize=7, width=0.6, length=2.5)
    ax.grid(axis="y", color=GRID, linewidth=0.5); ax.set_axisbelow(True)

def line(ax, pts, i, label):
    pts = sorted(pts)
    ax.plot([p[0] / 1000 for p in pts], [p[1] for p in pts], color=SERIES[i], linewidth=1.2, marker=MARKERS[i],
            markersize=3.6, markeredgewidth=0, label=label)

def save(fig, out, name):
    out.mkdir(parents=True, exist_ok=True)
    for ext in ("pdf", "png"):
        fig.savefig(out / f"{name}.{ext}", dpi=200, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    print(f"written {out / name}.pdf/.png")

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--e1", default="results/bench/*-ip12-flow")
    ap.add_argument("--e2", nargs="+", default=["results/bench/20261025T00*-m5-e2-flow-*",
                    "results/bench/20261027T17*-ip12-e2-flow-*", "results/bench/20261027T23*-ippro3-e2-flow-*",
                    "results/bench/20261028T11*-ipmini6-e2-flow-*",
                    "results/bench/20261031T17*-ks-e2-flow-*"])
    ap.add_argument("--out", default="docs/figures")
    a = ap.parse_args()
    out = pathlib.Path(a.out)
    plt.rcParams.update({"font.family": "sans-serif", "font.size": 7, "pdf.fonttype": 42, "axes.labelcolor": INK})
    med = lambda rs, k: statistics.median(float(r[k]) for r in rs)

    r1 = rows(a.e1)
    g = collections.defaultdict(list)
    for r in r1:
        if r["bloom"] == "1" and r["phase"] == "flow":
            g[(float(r["resScale"]), float(r["dotSize"]), int(r["dots"]))].append(r)
    dev = model(r1[0])
    fig, axs = plt.subplots(1, 2, figsize=(7.0, 2.6), sharey=True)
    for ax, res in zip(axs, sorted({k[0] for k in g}, reverse=True)):
        for i, z in enumerate(sorted({k[1] for k in g})):
            line(ax, [(k[2], med(v, "gpuP50")) for k, v in g.items() if k[:2] == (res, z)], i, f"dot size {z}")
        ax.axhline(1000 / 60 / 2, color=MUTED, linewidth=0.7, linestyle=(0, (3, 2)))
        ax.text(0.02, 1000 / 60 / 2 + 0.25, "half a 60 Hz frame", fontsize=6.5, color=MUTED, ha="left",
                transform=ax.get_yaxis_transform())
        w, h = r1[0]["width"], r1[0]["height"]
        ax.set_title(f"resolution scale {res} of {w} x {h}", fontsize=7.5, color=INK, loc="left")
        ax.set_xlabel("dots on screen (thousands)"); ax.set_ylim(0, None); ax.set_xlim(0, None); style(ax)
    axs[0].set_ylabel("GPU ms per frame (p50)")
    axs[0].legend(frameon=False, fontsize=6.5, loc="upper left")
    fig.text(0.99, -0.02, f"{dev}; flow phase, rings, bloom on; median of 3 repeats", ha="right",
             fontsize=6.5, color=MUTED)
    fig.tight_layout()
    save(fig, out, "fig_eval1_cost")
    dots = sorted({k[2] for k in g})
    e1 = []
    for res in sorted({k[0] for k in g}, reverse=True):
        sizes = sorted({k[1] for k in g if k[0] == res})
        tab = [[d] + [round(med(g[(res, z, d)], "gpuP50"), 3) if (res, z, d) in g else None for z in sizes] for d in dots]
        e1.append((f"res {res}", ["dots"] + [f"dot size {z}" for z in sizes], tab,
                   [(f"{dev}: GPU ms per frame, resolution scale {res}", "GPU ms (p50)", range(2, 2 + len(sizes)))]))
    book(out, "fig_eval1_cost", e1)

    # cpu on all cores is one series whatever the core count (10 on the M5, 6 on the A14, A15 and A19 Pro, 8 on the A12X)
    name = lambda r: r["method"] if r["method"] != "cpu" else "cpu, 1 thread" if r["threads"] == "1" else \
        f"cpu, {r['threads']} threads"
    slot = lambda m: 2 if m.startswith("cpu") and m != "cpu, 1 thread" else ("stateless", "compute", "", "cpu, 1 thread").index(m)
    devs = [rows(p) for p in a.e2]
    fig, axs = plt.subplots(len(devs), 2, figsize=(7.0, 2.3 * len(devs)), squeeze=False)
    e2 = []
    for row, r2 in zip(axs, devs):
        g = collections.defaultdict(list)
        for r in r2:
            if r["bloom"] == "1" and r["phase"] == "flow" and r["shape"] == "ring":
                g[(name(r), int(r["dots"]))].append(r)
        order = sorted({k[0] for k in g}, key=slot)
        for ax, (col, ylab) in zip(row, (("gpuP50", "GPU ms per frame (p50)"), ("cpuP50", "CPU ms per frame (p50)"))):
            for m in order:
                line(ax, [(k[1], med(v, col)) for k, v in g.items() if k[0] == m], slot(m), m)
            ax.set_xlabel("dots on screen (thousands)"); ax.set_ylabel(ylab); ax.set_ylim(0, None); ax.set_xlim(0, None); style(ax)
        row[0].set_title(f"{model(r2[0])}: GPU", fontsize=7.5, color=INK, loc="left")
        row[1].set_title("CPU (encode, plus the dot integration for cpu)", fontsize=7.5, color=INK, loc="left")
        row[1].legend(frameon=False, fontsize=6.5, loc="upper left")
        dots = sorted({k[1] for k in g})
        tab = [[d] + [round(med(g[(m, d)], c), 3) if (m, d) in g else None for c in ("gpuP50", "cpuP50") for m in order]
               for d in dots]
        e2.append((model(r2[0]), ["dots"] + [f"{m} {c}" for c in ("GPU ms", "CPU ms") for m in order], tab,
                   [(f"{model(r2[0])}: GPU ms per frame", "GPU ms (p50)", range(2, 2 + len(order))),
                    (f"{model(r2[0])}: CPU ms per frame", "CPU ms (p50)", range(2 + len(order), 2 + 2 * len(order)))]))
    fig.text(0.99, -0.01, f"flow, rings, dot size 0.034, {devs[0][0]['width']} x {devs[0][0]['height']} offscreen, "
             "bloom on; median of 3 repeats", ha="right", fontsize=6.5, color=MUTED)
    fig.tight_layout()
    save(fig, out, "fig_eval2_methods")
    book(out, "fig_eval2_methods", e2)

if __name__ == "__main__":
    main()
