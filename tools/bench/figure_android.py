#!/usr/bin/env python3
"""Android evaluation 2 figure (RE round 2, F14): GPU and CPU ms per frame against total dots for each method, one
row per phone (POCO X6 Pro, Galaxy A56, Galaxy Z Fold 8); ring flow, dot size 0.034, 1170 x 2532 offscreen, bloom on.
Points = median of the 3 process repeats, bars = lowest to highest repeat. GPU on a linear axis, CPU on a log axis (the
a56 CPU baseline reaches 230 ms). In the x6p GPU panel a dashed grey line gives the stateless curve of the evaluation 1
session (same phone, same configuration, a later session of the same day). Same look and markers as Fig. 4
(tools/bench/figures.py). Rows come from tools/bench/android_analysis.py (same launches, same validity rules).

  python3 tools/bench/figure_android.py [--out docs/figures]  ->  fig_eval2_android.pdf/.png/.xlsx
"""
import argparse, collections, pathlib, statistics, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import android_analysis as A
from figures import SERIES, MARKERS, INK, MUTED, style, save
from xlsx_book import book

PHONES = [("x6p", "POCO X6 Pro (Mali-G615)"), ("a56", "Galaxy A56 (Xclipse 540)"), ("fold8", "Galaxy Z Fold 8 (Adreno 840)")]
NAME = {"stateless": "stateless", "compute": "compute", "cpu x8": "cpu, 8 threads", "cpu x1": "cpu, 1 thread"}
SLOT = {"stateless": 0, "compute": 1, "cpu x8": 2, "cpu x1": 3}


def ring(rows):
    g = collections.defaultdict(list)
    for r in rows:
        if r["phase"] == "flow" and r["shape"] == "ring" and r["bloom"] == "1" and r["dotSize"] in ("0.034",) and r["resScale"] in ("1",):
            g[(r["_m"], int(r["dots"]))].append(r)
    return g


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", default="docs/figures")
    a = ap.parse_args()
    out = pathlib.Path(a.out)
    plt.rcParams.update({"font.family": "sans-serif", "font.size": 7, "pdf.fonttype": 42, "axes.labelcolor": INK})
    fig, axs = plt.subplots(len(PHONES), 2, figsize=(7.0, 2.3 * len(PHONES)), squeeze=False)
    sheets = []
    for row, (dev, title) in zip(axs, PHONES):
        checks = []
        g = ring(A.load(dev, "e2", False, checks))
        if not g:
            sys.exit(f"{dev}: no e2 ring rows")
        order = sorted({k[0] for k in g}, key=lambda m: SLOT[m])
        for ax, col in zip(row, ("gpuP50", "cpuP50")):
            for m in order:
                pts = sorted((d, [float(r[col]) for r in v]) for (mm, d), v in g.items() if mm == m)
                x = [p[0] / 1000 for p in pts]; med = [statistics.median(p[1]) for p in pts]
                lo = [md - min(p[1]) for md, p in zip(med, pts)]; hi = [max(p[1]) - md for md, p in zip(med, pts)]
                i = SLOT[m]
                ax.errorbar(x, med, yerr=[lo, hi], color=SERIES[i], linewidth=1.2, marker=MARKERS[i], markersize=3.6,
                            markeredgewidth=0, elinewidth=0.6, capsize=1.5, label=NAME[m])
            if col == "gpuP50" and dev == "x6p":
                e1 = collections.defaultdict(list)
                for r in A.load(dev, "e1", False, checks):
                    if r["phase"] == "flow" and r["shape"] == "ring" and r["bloom"] == "1" and r["dotSize"] == "0.034" \
                            and r["resScale"] == "1" and r["_m"] == "stateless" and r.get("_sub", "") != "e1ent":
                        e1[int(r["dots"])].append(float(r["gpuP50"]))
                pts = sorted((d, statistics.median(v)) for d, v in e1.items())
                ax.plot([p[0] / 1000 for p in pts], [p[1] for p in pts], color=MUTED, linewidth=0.9, linestyle=(0, (3, 2)),
                        label="stateless, evaluation 1 session")
                ax.legend(frameon=False, fontsize=6, loc="upper left")
            ax.set_xlabel("dots on screen (thousands)"); ax.set_xlim(0, None); style(ax)
            if col == "gpuP50":
                ax.set_ylabel("GPU ms per frame (p50)"); ax.set_ylim(0, None)
            else:
                ax.set_ylabel("CPU ms per frame (p50, log)"); ax.set_yscale("log")
        row[0].set_title(f"{title}: GPU", fontsize=7.5, color=INK, loc="left")
        row[1].set_title("CPU (encode, plus the dot integration for cpu)", fontsize=7.5, color=INK, loc="left")
        if dev != "x6p":
            pass
        row[1].legend(frameon=False, fontsize=6, loc="upper left")
        dots = sorted({k[1] for k in g})
        tab = [[d] + [round(statistics.median(float(r[c]) for r in g[(m, d)]), 3) if (m, d) in g else None
                      for c in ("gpuP50", "cpuP50") for m in order] for d in dots]
        sheets.append((title.split(" (")[0], ["dots"] + [f"{NAME[m]} {c}" for c in ("GPU ms", "CPU ms") for m in order], tab,
                       [(f"{title}: GPU ms per frame", "GPU ms (p50)", range(2, 2 + len(order))),
                        (f"{title}: CPU ms per frame", "CPU ms (p50)", range(2 + len(order), 2 + 2 * len(order)))]))
    fig.text(0.99, -0.01, "flow, rings, dot size 0.034, 1170 x 2532 offscreen, bloom on; median of 3 repeats, bars: lowest to highest repeat",
             ha="right", fontsize=6.5, color=MUTED)
    fig.tight_layout()
    save(fig, out, "fig_eval2_android")
    book(out, "fig_eval2_android", sheets)


if __name__ == "__main__":
    main()
