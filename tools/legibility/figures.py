#!/usr/bin/env python3
"""Evaluation 4 figures (PDF for the manuscript, PNG to look at) from a legibility sweep (tools/legibility/sweep.py).

  tools/legibility/figures.py results/legibility/<sweep> [--out docs/figures] [--ns-per-dot 86.9]

fig_eval4_iou_dots:   IoU against dots per enemy, one panel per shape (henchmen at scale 0.9, bosses at 2.1), one
                      line per dot size; filled markers where recognised >= 0.9; dashed line at the IoU criterion; top
                      axis = iPhone 12 GPU time per enemy from the evaluation 1 slope.
fig_eval4_assembly:   IoU against time after spawn, one panel per shape, one line per dot count (dot size 0.034);
                      filled markers where recognised >= 0.9.
fig_shapes:           the nine shapes' ideal tracks (the points every method's dots follow; strays off).
fig_eval4_iou_dots and fig_eval4_assembly also get an Excel workbook (.xlsx, one sheet per shape: the plotted means
plus a native chart). Small multiples keep every panel at three series (the palette's all-pairs-safe slots); markers differ per series.
"""
import argparse, collections, csv, pathlib, statistics, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.ticker
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "bench"))
from xlsx_book import book

SERIES = ["#2a78d6", "#eb6834", "#1baf7a"]      # categorical slots 1-3 (validated all-pairs, light surface)
MARKERS = ["o", "s", "^"]
INK, MUTED, GRID = "#0b0b0b", "#52514e", "#e4e3df"
ORDER = ["ring", "disc", "tri", "square", "diamond", "cross", "dart", "mandala", "crab"]
REC, IOU = 0.9, 0.6
ACTIVE_S = 2.9   # the core makes an enemy solid, hittable and dangerous at delaySpread + assembleDuration

def load(p):
    with open(p, newline="") as f:
        return list(csv.DictReader(f))

def style(ax):
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    for s in ("left", "bottom"):
        ax.spines[s].set_color(MUTED); ax.spines[s].set_linewidth(0.6)
    ax.tick_params(colors=MUTED, labelsize=7, width=0.6, length=2.5)
    ax.grid(axis="y", color=GRID, linewidth=0.5); ax.set_axisbelow(True)

def series(ax, xs, ys, rec, i, label):
    ax.plot(xs, ys, color=SERIES[i], linewidth=1.2, label=label, zorder=2)
    for x, y, r in zip(xs, ys, rec):
        ax.plot([x], [y], MARKERS[i], markersize=3.6, zorder=3, markeredgewidth=0.8, markeredgecolor=SERIES[i],
                markerfacecolor=SERIES[i] if r >= REC else "white")

def grid_fig():
    fig, axs = plt.subplots(3, 3, figsize=(7.0, 6.2), sharey=True)
    return fig, axs.ravel()

def save(fig, out, name):
    out.mkdir(parents=True, exist_ok=True)
    for ext in ("pdf", "png"):
        fig.savefig(out / f"{name}.{ext}", dpi=200, bbox_inches="tight", facecolor="white")
    plt.close(fig)
    print(f"written {out / name}.pdf/.png")

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dir")
    ap.add_argument("--out", default="docs/figures")
    ap.add_argument("--ns-per-dot", type=float, default=86.9)
    a = ap.parse_args()
    d, out = pathlib.Path(a.dir), pathlib.Path(a.out)
    plt.rcParams.update({"font.family": "sans-serif", "font.size": 7, "pdf.fonttype": 42, "axes.labelcolor": INK})

    g = collections.defaultdict(list)
    for r in load(d / "steady.csv"):
        g[(r["shape"], float(r["scale"]), float(r["dotSize"]), int(r["dots"]))].append(r)
    m = lambda rs, k: statistics.mean(float(r[k]) for r in rs)
    fig, axs = grid_fig()
    for ax, sh in zip(axs, ORDER):
        sc = 2.1 if sh in ("mandala", "crab") else 0.9
        for i, z in enumerate(sorted({k[2] for k in g})):
            ds = sorted(k[3] for k in g if k[:3] == (sh, sc, z))
            series(ax, ds, [m(g[(sh, sc, z, x)], "iou") for x in ds], [m(g[(sh, sc, z, x)], "recognised") for x in ds], i, f"dot size {z}")
        ax.axhline(IOU, color=MUTED, linewidth=0.7, linestyle=(0, (3, 2)), zorder=1)
        ax.set_xscale("log", base=2); ax.set_xticks([8, 32, 128, 512]); ax.set_xticklabels(["8", "32", "128", "512"])
        ax.xaxis.set_minor_locator(matplotlib.ticker.NullLocator())
        ax.set_ylim(0, 1); style(ax)
        ax.set_title(f"{sh} (scale {sc})", fontsize=7.5, color=INK, loc="left")
        top = ax.secondary_xaxis("top", functions=(lambda x: x * a.ns_per_dot / 1000, lambda u: u * 1000 / a.ns_per_dot))
        top.xaxis.set_major_locator(matplotlib.ticker.FixedLocator([1, 5, 20, 80]))
        top.xaxis.set_major_formatter(matplotlib.ticker.FixedFormatter(["1", "5", "20", "80"]))
        top.xaxis.set_minor_locator(matplotlib.ticker.NullLocator())
        top.tick_params(colors=MUTED, labelsize=6, width=0.6, length=2)
        top.spines["top"].set_color(MUTED); top.spines["top"].set_linewidth(0.6)
    for ax in axs[6:]:
        ax.set_xlabel("dots per enemy")
    for ax in axs[::3]:
        ax.set_ylabel("IoU with ideal silhouette")
    axs[1].text(0.5, 1.32, f"top axis: reference conversion, iPhone 12 ring slope {a.ns_per_dot} ns per dot (us per enemy)", transform=axs[1].transAxes,
                ha="center", fontsize=6.5, color=MUTED)
    h, l = axs[0].get_legend_handles_labels()
    fig.legend(h, l, loc="lower center", ncol=3, frameon=False, bbox_to_anchor=(0.5, -0.035), fontsize=7)
    fig.text(0.5, -0.055, f"filled marker: recognised >= {REC}; dashed line: IoU {IOU}", ha="center", fontsize=6.5, color=MUTED)
    fig.tight_layout(h_pad=1.6)
    save(fig, out, "fig_eval4_iou_dots")
    sheets = []
    for sh in ORDER:
        sc = 2.1 if sh in ("mandala", "crab") else 0.9
        zs = sorted({k[2] for k in g})
        ds = sorted({k[3] for k in g if k[:2] == (sh, sc)})
        cell = lambda z, x, col: round(m(g[(sh, sc, z, x)], col), 4) if (sh, sc, z, x) in g else None
        sheets.append((sh, ["dots per enemy"] + [f"IoU, dot size {z}" for z in zs] + [f"recognised, dot size {z}" for z in zs],
                       [[x] + [cell(z, x, "iou") for z in zs] + [cell(z, x, "recognised") for z in zs] for x in ds],
                       [(f"{sh} (scale {sc}): IoU with ideal silhouette", "IoU", range(2, 2 + len(zs)))]))
    book(out, "fig_eval4_iou_dots", sheets)

    ga = collections.defaultdict(list)
    for r in load(d / "assembly.csv"):
        ga[(r["shape"], int(r["dots"]), float(r["time"]))].append(r)
    fig, axs = grid_fig()
    for ax, sh in zip(axs, ORDER):
        dl = sorted({k[1] for k in ga if k[0] == sh})
        for i, n in enumerate(dl):
            ts = sorted(k[2] for k in ga if k[:2] == (sh, n))
            series(ax, ts, [m(ga[(sh, n, t)], "iou") for t in ts], [m(ga[(sh, n, t)], "recognised") for t in ts], i, f"{n} dots")
        ax.axhline(IOU, color=MUTED, linewidth=0.7, linestyle=(0, (3, 2)), zorder=1)
        ax.axvline(ACTIVE_S, color=MUTED, linewidth=0.7, linestyle=(0, (1, 1.5)), zorder=1)
        ax.set_ylim(0, 1); ax.set_xlim(0, 4); style(ax)
        sc = ga[(sh, dl[0], 0.0)][0]["scale"] if (sh, dl[0], 0.0) in ga else ""
        ax.set_title(f"{sh} (scale {float(sc)})", fontsize=7.5, color=INK, loc="left")
        if sh in ("ring", "mandala"):                 # henchmen share 64/128/256 dots, bosses 256/512/1024
            ax.legend(frameon=False, fontsize=6, loc="lower right", handlelength=1.2)
    for ax in axs[6:]:
        ax.set_xlabel("time after spawn (s)")
    for ax in axs[::3]:
        ax.set_ylabel("IoU with ideal silhouette")
    fig.text(0.99, -0.01, f"dot size 0.034; filled marker: recognised >= {REC}; dashed: IoU {IOU}; dotted: enemy active ({ACTIVE_S} s)", ha="right", fontsize=6.5, color=MUTED)
    fig.tight_layout(h_pad=1.2)
    save(fig, out, "fig_eval4_assembly")
    sheets = []
    for sh in ORDER:
        dl = sorted({k[1] for k in ga if k[0] == sh})
        ts = sorted({k[2] for k in ga if k[0] == sh})
        cell = lambda n, t, col: round(m(ga[(sh, n, t)], col), 4) if (sh, n, t) in ga else None
        sheets.append((sh, ["time after spawn (s)"] + [f"IoU, {n} dots" for n in dl] + [f"recognised, {n} dots" for n in dl],
                       [[t] + [cell(n, t, "iou") for n in dl] + [cell(n, t, "recognised") for n in dl] for t in ts],
                       [(f"{sh}: IoU after spawn (dot size 0.034)", "IoU", range(2, 2 + len(dl)))]))
    book(out, "fig_eval4_assembly", sheets)

    pts = collections.defaultdict(list)
    for r in load(d / "ideal_track.csv"):
        pts[r["name"]].append((float(r["x"]), float(r["y"])))
    fig, axs = plt.subplots(1, 9, figsize=(7.0, 1.05))
    for ax, sh in zip(axs, ORDER):
        xy = pts[sh][::4]                            # 5000 of the 20000 track samples
        ax.scatter([p[0] for p in xy], [p[1] for p in xy], s=0.15, color=SERIES[0], linewidths=0, rasterized=True)
        e = 1.05 * max(max(abs(p[0]), abs(p[1])) for p in xy)
        ax.set_xlim(-e, e); ax.set_ylim(-e, e); ax.set_aspect("equal"); ax.axis("off")
        ax.set_title(sh, fontsize=7, color=INK)
    fig.tight_layout(w_pad=0.4)
    save(fig, out, "fig_shapes")

if __name__ == "__main__":
    main()
