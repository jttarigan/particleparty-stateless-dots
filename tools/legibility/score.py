#!/usr/bin/env python3
"""Evaluation 4: legibility scores for field captures (`--capture x.png --field N --shape S ...` writes x.png + x.json).

  tools/legibility/score.py build/ideal_track.csv cap1.png [cap2.png ...] [--sigma 0.06] [--tau 0.35] [--csv out.csv]

For every enemy in a capture: crop a square around it (1.5 x its extent), take the luminance, and build the ideal
silhouette from the dot model's own track (`ideal_track.csv`, strays off) placed with the enemy's position, rotation and
scale and dilated by the dot radius. Both images are blurred with a Gaussian of `sigma` x scale world units (the
viewer integrating nearby dots into a line) and thresholded at `tau` x their 99.5th percentile. Scores:
  iou       intersection over union of the two blurred masks
  coverage  share of the ideal track points within 2 sigma of a lit pixel (gaps in the outline)
  match     the shape whose ideal correlates best with the blurred capture, within the size class (a henchman against
            the 7 henchmen, a boss against the 2 bosses: bosses spawn at 2.1x and henchmen at 0.6-0.9x scale, so size
            already tells them apart; at equal scale the mandala looks like a filled disc), each tried at 24 rotations (the matcher knows position and scale, not the rotation); both downsampled to
            64 x 64 first. recognised = match is the true shape (match "none" when the crop holds no visible dots); corr_margin = best true-shape correlation minus the
            best other shape's
Enemies within 1.5 units of the arena centre are skipped (the player's orb sits there); use a field of 18 (3 x 6
cells, none centred).
Writes one row per enemy (and prints per-capture means).
"""
import argparse, csv, json, pathlib, sys
import numpy as np
from PIL import Image
from scipy import ndimage

def load_ideal(path):
    pts = {}
    with open(path, newline="") as f:
        for r in csv.DictReader(f):
            pts.setdefault(r["name"], []).append((float(r["x"]), float(r["y"])))
    return {k: np.array(v, dtype=np.float32) for k, v in pts.items()}

def luminance(png):
    a = np.asarray(Image.open(png).convert("RGB"), dtype=np.float32) / 255.0
    return 0.2126 * a[..., 0] + 0.7152 * a[..., 1] + 0.0722 * a[..., 2]

def ideal_image(pts, e, ppu, x0, y0, n, dot_px):
    """Rasterise the ideal track of a shape, posed like entity e, into an n x n crop whose top-left pixel is (x0, y0)."""
    c, s = np.cos(e["rot"]), np.sin(e["rot"])
    wx = (pts[:, 0] * c - pts[:, 1] * s) * e["scale"] + e["x"]
    wy = (pts[:, 0] * s + pts[:, 1] * c) * e["scale"] + e["y"]
    return wx, wy

def to_px(wx, wy, ppu, W, H):
    return W / 2 + wx * ppu, H / 2 - wy * ppu

BOSSES = ("mandala", "crab")

def make_templates(ideal, scale, rot, ppu, n, sig, dot_px, nrot=24, m=64):
    """Blurred, normalised 64 x 64 images of every shape centred in an n-pixel crop, at nrot rotations."""
    f = m / n
    out = {}
    for name, pts in ideal.items():
        ts = []
        for j in range(nrot):
            th = rot + 2 * np.pi * j / nrot
            c, s = np.cos(th), np.sin(th)
            px = ((pts[:, 0] * c - pts[:, 1] * s) * scale * ppu + n / 2) * f
            py = (-(pts[:, 0] * s + pts[:, 1] * c) * scale * ppu + n / 2) * f
            img = np.zeros((m, m), np.float32)
            ix, iy = np.floor(px).astype(int), np.floor(py).astype(int)
            ok = (ix >= 0) & (iy >= 0) & (ix < m) & (iy < m)
            np.add.at(img, (iy[ok], ix[ok]), 1.0)
            img = ndimage.gaussian_filter(np.minimum(img, 1.0), max(sig * f, 0.5) + dot_px * f * 0.5)
            img -= img.mean(); img /= np.sqrt((img * img).sum()) + 1e-12
            ts.append(img)
        out[name] = ts
    return out

def score_capture(png, ideal, sigma_u, tau, extent, extra_taus=()):
    """extra_taus: further thresholds; each adds a column iou_tau<t> (recognition and coverage do not depend on tau)."""
    meta = json.load(open(pathlib.Path(png).with_suffix(".json")))
    W, H, ppu = meta["width"], meta["height"], meta["ppu"]
    lum = luminance(png)
    rows, templates = [], {}
    for k, e in enumerate(meta["entities"]):
        if abs(e["x"]) < 1.5 and abs(e["y"]) < 1.5:
            continue
        true = meta["shape"]
        half = 1.5 * extent[true] * e["scale"] * ppu
        cx, cy = to_px(e["x"], e["y"], ppu, W, H)
        x0, y0, n = int(round(cx - half)), int(round(cy - half)), int(round(2 * half))
        if x0 < 0 or y0 < 0 or x0 + n > W or y0 + n > H:
            continue                                   # off screen (the field fills the arena; edge cells may clip)
        crop = lum[y0:y0 + n, x0:x0 + n]
        sig = sigma_u * e["scale"] * ppu
        dot_px = meta["dotSize"] * ppu * (0.75 + 0.25 * np.sqrt(max(e["scale"], 0.1)))
        def ideal_crop(name):
            wx, wy = ideal_image(ideal[name], e, ppu, x0, y0, n, dot_px)
            px, py = to_px(wx, wy, ppu, W, H)
            img = np.zeros((n, n), np.float32)
            ix, iy = np.round(px - x0).astype(int), np.round(py - y0).astype(int)
            ok = (ix >= 0) & (iy >= 0) & (ix < n) & (iy < n)
            img[iy[ok], ix[ok]] = 1.0
            img = ndimage.binary_dilation(img > 0, iterations=max(1, int(round(dot_px)))).astype(np.float32)
            return img, ix[ok], iy[ok]
        blur = ndimage.gaussian_filter(crop, sig)
        mask_r = blur > tau * np.percentile(blur, 99.5)
        ic, ix, iy = ideal_crop(true)
        bi = ndimage.gaussian_filter(ic, sig)
        mask_i = bi > tau * np.percentile(bi, 99.5)
        iou = float((mask_r & mask_i).sum() / max((mask_r | mask_i).sum(), 1))
        p_r, p_i = np.percentile(blur, 99.5), np.percentile(bi, 99.5)
        iou_x = {f"iou_tau{t}": float(((blur > t * p_r) & (bi > t * p_i)).sum() / max(((blur > t * p_r) | (bi > t * p_i)).sum(), 1))
                 for t in extra_taus}
        lit = crop > 0.5 * np.percentile(crop, 99.9)
        dist = ndimage.distance_transform_edt(~lit)
        cov = float((dist[iy, ix] <= 2 * sig).mean()) if len(ix) else float("nan")
        # recognition: blurred capture at 64 x 64 against every shape at 24 rotations (templates depend only on the
        # crop geometry, scale and rotation, so they are built once per capture)
        small = ndimage.zoom(blur, 64.0 / n, order=1)[:64, :64]
        a = small - small.mean(); a /= np.sqrt((a * a).sum()) + 1e-12
        key = (n, round(e["scale"], 4), round(e["rot"], 4))
        if key not in templates:
            templates[key] = make_templates(ideal, e["scale"], e["rot"], ppu, n, sig, dot_px)
        corr = {name: float(max((a * t).sum() for t in ts)) for name, ts in templates[key].items() if (name in BOSSES) == (true in BOSSES)}
        match = max(corr, key=corr.get)
        if crop.max() < 0.02 or corr[match] <= 0:      # nothing visible yet (dots still far out or transparent)
            match = "none"
        rows.append({"capture": pathlib.Path(png).name, "shape": true, "tick": meta["tick"], "time": meta["time"],
                     "dots": e["dots"], "dotSize": meta["dotSize"], "scale": e["scale"], "method": meta["method"],
                     "entity": k, "iou": iou, "coverage": cov, "match": match, "recognised": int(match == true),
                     "corr_true": corr[true], "corr_margin": corr[true] - max(v for kk, v in corr.items() if kk != true), **iou_x})
    return rows

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("ideal")
    ap.add_argument("captures", nargs="+")
    ap.add_argument("--sigma", type=float, default=0.06, help="blur, in shape units (x scale)")
    ap.add_argument("--tau", type=float, default=0.35, help="mask threshold, fraction of the 99.5th percentile")
    ap.add_argument("--csv")
    a = ap.parse_args()
    ideal = load_ideal(a.ideal)
    extent = {k: float(np.abs(v).max()) for k, v in ideal.items()}
    allrows = []
    for png in a.captures:
        rows = score_capture(png, ideal, a.sigma, a.tau, extent)
        allrows += rows
        if rows:
            m = lambda k: np.nanmean([r[k] for r in rows])
            print(f"{pathlib.Path(png).name}: n {len(rows)} iou {m('iou'):.3f} coverage {m('coverage'):.3f} recognised {m('recognised'):.2f}")
    if a.csv and allrows:
        with open(a.csv, "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=list(allrows[0].keys())); w.writeheader(); w.writerows(allrows)
        print(f"written {a.csv} ({len(allrows)} rows)")

if __name__ == "__main__":
    main()
