#!/usr/bin/env python3
"""Fig. 2 for PeerJ: the nine ideal shape tracks as a 3 x 3 grid (same data and drawing as fig_shapes in
tools/legibility/figures.py, which lays them out 1 x 9; PeerJ wants raster figures 900-3000 px in width AND height,
and the strip is 6.7:1). Layout only.

  python3 tools/peerj/fig_shapes_grid.py results/legibility/20261026T022425Z -> docs/figures/fig_shapes_grid.pdf/.png
  python3 tools/peerj/fig_shapes_grid.py results/fig2/<UTC>/track_strays.csv 8   (12-06; every 8th sample = 2500 per shape, the author: dots with their strays,
      sampled from the same dot function with the game's stray values, so the shapes are not drawn as solid bands)
"""
import collections, pathlib, sys
ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/legibility"))
import figures as F  # noqa: E402
import matplotlib.pyplot as plt  # noqa: E402

d = pathlib.Path(sys.argv[1])
csv = d if d.suffix == ".csv" else d / "ideal_track.csv"
plt.rcParams.update({"font.family": "sans-serif", "font.size": 7, "pdf.fonttype": 42, "axes.labelcolor": F.INK})
pts = collections.defaultdict(list)
for r in F.load(csv):
    pts[r["name"]].append((float(r["x"]), float(r["y"])))
fig, axs = plt.subplots(3, 3, figsize=(4.2, 4.4))
for ax, sh in zip(axs.flat, F.ORDER):
    step = int(sys.argv[2]) if len(sys.argv) > 2 else 4   # 4: 5000 of the 20000 samples, as in figures.py
    xy = pts[sh][::step]
    size = 0.3 * (step / 4) ** 0.5                        # fewer, slightly larger dots for sparser samples
    ax.scatter([p[0] for p in xy], [p[1] for p in xy], s=size, color=F.SERIES[0], linewidths=0, rasterized=True)
    e = 1.05 * max(max(abs(p[0]), abs(p[1])) for p in xy)
    ax.set_xlim(-e, e); ax.set_ylim(-e, e); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title(sh, fontsize=8, color=F.INK)
fig.tight_layout(w_pad=0.6, h_pad=0.8)
F.save(fig, ROOT / "docs/figures", "fig_shapes_grid")
