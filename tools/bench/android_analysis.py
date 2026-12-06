#!/usr/bin/env python3
"""Android evaluations 1 and 2: select the valid launches, check them, and compute the paper's cost models.

  tools/bench/android_analysis.py [--out docs/data/android] [--drop-order0]

Data selection (DATA below): per device and part, the series whose launches the paper uses (one complete series per
part; a56 e2 adds the 11-29 relaunch of its one failed launch). A launch is used only if
  - its row in the series' launches.csv says ok (or it is a listed extra launch),
  - its own status_final.txt starts with "done",
  - its env_before.txt shows the expected TIMING APK md5 for that device's session,
  - its notes.txt has no WARNING line (screen off/unreadable, not on top, lifecycle, validation in logcat),
  - every summary.csv row has gpuValid 1 and inflight 1.
Every exclusion is listed in checks.md. Within a configuration (device, method, threads, phase, shape, tier, entities,
dots, dot size, resolution, bloom) the stateHash must be the same across repeats and methods (the simulation is shared).

Statistics (as for the Apple tables, docs/data/*costmodels.md): per configuration the median gpuP50 / cpuP50 over the
three process repeats; per curve a least-squares line over the dot counts, fixed (ms) + slope (ns per dot), with the
standard error of the slope (s / sqrt(Sxx), n - 2 degrees of freedom) and R^2. Where R^2 < 0.95 only the range of
the medians is given (Table 2/3 rule). CPU time of stateless and compute is "flat" (range); the cpu method is fitted.

--drop-order0: leave out every config that ran first in its launch (warm-up check, PROJECT_STATE 11-28: one first
config ran +17 %); checks.md always reports the order-0 sensitivity.
"""
import argparse, csv, math, pathlib, re, statistics, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
RES = ROOT / "results" / "android"

# timing APK md5 per session (env_before apk_md5); x6p/a56 11-28/29 = build 32b8559-dirty, fold8 12-01 = 87d0220
TIMING_MD5 = {"x6p": {"3d3cf190dd95019b03ffe119e4246a91"}, "a56": {"3d3cf190dd95019b03ffe119e4246a91"},
              "fold8": {"0242c7448622198f8e1bd77e01734a90"}}
DATA = {
    "x6p":   {"e2": ["series-20261128T100321Z-x6p-e2"], "e1": ["series-20261128T134501Z-x6p-e1"]},
    "a56":   {"e2": ["series-20261128T223445Z-a56-e2"], "e1t": ["series-20261128T234229Z-a56-e1t"],
              "_extra_e2": ["20261129T082526Z-a56-death-compute-r0"]},   # relaunch of the one failed e2 launch
    "fold8": {"e2": ["series-20261201T111032Z-fold8-e2"], "e1t": ["series-20261201T115318Z-fold8-e1t"]},
}
LABEL_RE = re.compile(r"-r(\d)$")
CFG = ["method", "threads", "phase", "shape", "tier", "entities", "dots", "dotSize", "resScale", "bloom"]
SIM = ["phase", "shape", "tier", "entities", "dots"]   # what the stateHash depends on (dot size etc. are render-only)


def fit(xs, ys):
    n = len(xs)
    if n < 3:
        return None
    mx, my = sum(xs) / n, sum(ys) / n
    sxx = sum((x - mx) ** 2 for x in xs)
    b = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sxx
    a = my - b * mx
    ss_res = sum((y - (a + b * x)) ** 2 for x, y in zip(xs, ys))
    ss_tot = sum((y - my) ** 2 for y in ys)
    se = math.sqrt(ss_res / (n - 2) / sxx)
    return {"fixed": a, "ns": b * 1e6, "se": se * 1e6, "r2": 1 - ss_res / ss_tot if ss_tot > 0 else 1.0}


def model(xs, ys, flat=False):
    """Table text: 'fixed + slope ± se (R²)', 'range lo-hi (R²)' or 'flat, lo-hi'."""
    lo, hi = min(ys), max(ys)
    rng = f"{lo:.2f}" if f"{lo:.2f}" == f"{hi:.2f}" else f"{lo:.2f}-{hi:.2f}"
    f = fit(xs, ys)
    if flat:   # DA-20261201-1 F7: the slope is shown, not assumed
        return (f"flat, {rng} (slope {f['ns']:.1f} ± {f['se']:.1f})" if f else f"flat, {rng}"), f
    if not f:
        return f"range {rng}", None
    if f["r2"] < 0.95:
        return f"range {rng} ({f['r2']:.3f})", f
    return f"{f['fixed']:.2f} + {f['ns']:.1f} ± {f['se']:.1f} ({f['r2']:.3f})", f   # DA F1: 3 decimals (H1 threshold 0.99)


def launches(dev, part):
    """[(runid folder, label)] of the ok launches of the part's series, plus listed extras; excluded -> reasons."""
    out, excl = [], []
    for s in DATA[dev].get(part, []):
        lc = RES / s / "launches.csv"
        if not lc.exists():
            sys.exit(f"missing {lc}")
        for r in csv.DictReader(open(lc, newline="")):
            if r["status"] != "ok":
                excl.append(f"{dev} {part} {r['label']}: launch status {r['status']}")
                continue
            out.append((RES / r["runid"], r["label"]))
    for x in DATA[dev].get("_extra_" + part, []):
        out.append((RES / x, x.split("Z-", 1)[1]))
    return out, excl


def check_launch(dev, folder):
    reasons = []
    st = (folder / "status_final.txt").read_text().strip() if (folder / "status_final.txt").exists() else ""
    if not st.startswith("done"):
        reasons.append(f"status_final '{st[:60]}'")
    env = (folder / "env_before.txt").read_text(errors="replace") if (folder / "env_before.txt").exists() else ""
    m = re.search(r"apk_md5=([0-9a-f]{32})", env)
    if not m or m.group(1) not in TIMING_MD5[dev]:
        reasons.append(f"apk_md5 {m.group(1) if m else 'missing'} is not the timing APK")
    notes = (folder / "notes.txt").read_text(errors="replace") if (folder / "notes.txt").exists() else ""
    if "WARNING" in notes:
        reasons.append("WARNING in notes: " + next(l for l in notes.splitlines() if "WARNING" in l)[:80])
    if not (folder / "summary.csv").exists():
        reasons.append("no summary.csv")
    return reasons


def load(dev, part, drop0, checks):
    rows = []
    ls, excl = launches(dev, part)
    checks += excl
    for folder, label in ls:
        bad = check_launch(dev, folder)
        if bad:
            checks.append(f"{dev} {part} {label}: EXCLUDED ({'; '.join(bad)})")
            continue
        m = LABEL_RE.search(label)
        rep = int(m.group(1)) if m else -1
        srows = list(csv.DictReader(open(folder / "summary.csv", newline="")))
        badrows = [r for r in srows if r.get("gpuValid") != "1" or r.get("inflight") != "1"]
        if not srows or badrows:   # the whole launch goes (CC-20261201-4 F1)
            checks.append(f"{dev} {part} {label}: EXCLUDED ({len(badrows)} rows with gpuValid/inflight != 1 of {len(srows)})")
            continue
        for r in srows:
            r["_rep"], r["_label"], r["_dev"] = rep, label, dev
            # DA-20261201-1 F3: e1 holds two sweeps (e1flow grid, e1ent entity sweep) that share a config at 40,001 dots
            r["_sub"] = label.split("-")[1] if part.startswith("e1") else ""
            # the cpu method's thread count: 'cpu1' launches ask for 1 thread, the others for all cores
            r["_m"] = "cpu x1" if r["method"] == "cpu" and r["threads"] == "1" else (f"cpu x{r['threads']}" if r["method"] == "cpu" else r["method"])
            if drop0 and r.get("order") == "0":
                continue
            rows.append(r)
    return rows


def medians(rows, stat):
    """{config tuple: (median, n, spread)} over repeats."""
    g = {}
    for r in rows:
        k = tuple(r[c] for c in CFG[2:]) + (r["_m"], r.get("_sub", ""))
        g.setdefault(k, []).append(float(r[stat]))
    return {k: (statistics.median(v), len(v), max(v) - min(v)) for k, v in g.items()}


def hash_check(rows, checks, dev):
    g = {}
    for r in rows:
        g.setdefault(tuple(r[c] for c in SIM), set()).add(r["stateHash"])
    bad = {k: v for k, v in g.items() if len(v) > 1}
    for k, v in bad.items():
        checks.append(f"{dev}: stateHash differs for {dict(zip(SIM, k))}: {sorted(v)}")
    empty = [r["_label"] for r in rows if not r.get("stateHash", "").strip() or set(r["stateHash"].strip()) == {"0"}]
    if bad or empty:   # CC-20261201-4 F3: enforced, not only reported
        sys.exit(f"{dev}: stateHash check FAILED ({len(bad)} configs differ, {len(empty)} rows empty/zero); see the messages above:\n" + "\n".join(checks[-len(bad) - 1:]))
    checks.append(f"{dev}: stateHash equal across repeats and methods in {len(g) - len(bad)}/{len(g)} simulation configs")


def order0_check(rows, checks, dev, part):
    """Ratio of each order-0 row's gpuP50 to the median of the same config's other repeats."""
    g = {}
    for r in rows:
        g.setdefault(tuple(r[c] for c in CFG[2:]) + (r["_m"],), []).append(r)
    ratios, others, skipped = [], [], 0
    if not any(r.get("order") for r in rows):
        checks.append(f"{dev} {part}: no order column, warm-up check not possible"); return
    for k, rs in g.items():
        for r in rs:
            rest = [float(x["gpuP50"]) for x in rs if x is not r and x.get("order") != "0"]   # F2: order-0 repeats never in the baseline
            if not rest:
                skipped += 1
                continue
            q = float(r["gpuP50"]) / statistics.median(rest)
            (ratios if r.get("order") == "0" else others).append(q)
    if ratios:
        checks.append(f"{dev} {part}: order-0 configs gpuP50 / median of their other repeats: median {statistics.median(ratios):.3f}, "
                      f"max {max(ratios):.3f}, n {len(ratios)} (other configs: median {statistics.median(others):.3f}, max {max(others):.3f}); "
                      f"{skipped} rows without a non-order-0 repeat skipped")


def fnum(v):
    """Canonical text of a float field ('1.0' and '1' -> '1'; '0.0340' -> '0.034') so keys compare numerically (F5)."""
    return f"{float(v):g}"


def curves(rows, stat, flatmethods=()):
    """Per (method, phase, shape, dotSize, res, bloom): dots -> median; returns {key: (xs, ys, spreads)}."""
    med = medians(rows, stat)
    c = {}
    for k, (v, n, sp) in med.items():
        d = dict(zip(CFG[2:] + ["_m", "_sub"], k))
        key = (d["_m"], d["phase"], d["shape"], d["entities"], fnum(d["dotSize"]), fnum(d["resScale"]), d["bloom"], d["tier"], d["_sub"])
        c.setdefault(key, []).append((int(d["dots"]), v, n, sp))
    return {k: sorted(v) for k, v in c.items()}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=str(ROOT / "docs" / "data" / "android"))
    ap.add_argument("--drop-order0", action="store_true")
    a = ap.parse_args()
    out = pathlib.Path(a.out); out.mkdir(parents=True, exist_ok=True)
    checks, md = [], []
    sfx = " (order-0 configs dropped)" if a.drop_order0 else ""
    md.append(f"# Android cost models{sfx}\n")
    md.append("Generated by tools/bench/android_analysis.py. GPU/CPU ms per frame = fixed (ms) + slope ± SE (ns per dot) (R²); "
              "median of the process repeats per point; R² < 0.95 -> range only.\n")
    for dev in DATA:
        e2 = load(dev, "e2", a.drop_order0, checks)
        e1part = "e1" if "e1" in DATA[dev] else "e1t"
        e1 = load(dev, e1part, a.drop_order0, checks)
        allrows = e2 + e1
        if not allrows:
            checks.append(f"{dev}: no data"); continue
        hash_check(allrows, checks, dev)
        if not a.drop_order0:
            order0_check(e2, checks, dev, "e2"); order0_check(e1, checks, dev, e1part)
        r0 = allrows[0]
        md.append(f"## {dev}: {r0['device']} | {r0['gpu']} | {r0['os']} | driver {r0['driverName']} {r0['driverInfo']} | build {r0['build']}\n")
        reps = sorted({r["_rep"] for r in allrows})
        md.append(f"launches: e2 {len({r['_label'] for r in e2})}, {e1part} {len({r['_label'] for r in e1})}; repeats {reps}; threads (cpu all cores) "
                  f"{sorted({r['threads'] for r in e2 if r['method'] == 'cpu' and r['threads'] != '1'})}\n")
        # Table 3: flow, ring, 0.034, res 1, bloom 1 and 0, per method
        g, cp = curves(e2, "gpuP50"), curves(e2, "cpuP50")
        md.append("### Table 3 (evaluation 2, ring flow, dot size 0.034, full resolution)\n")
        md.append("| bloom | method | GPU time | CPU time | points (dots: reps) | max spread gpuP50 ms |")
        md.append("|---|---|---|---|---|---:|")
        for bloom in ("1", "0"):
            keys = sorted(k for k in g if k[1] == "flow" and k[2] == "ring" and k[3] == "101" and k[4] == "0.034" and k[5] == "1" and k[6] == bloom)
            for key in keys:
                pts = g[key]; cpts = cp[key]
                if len(pts) != 7 or any(p[2] != 3 for p in pts):
                    checks.append(f"{dev}: Table 3 {key[0]} bloom {bloom}: {len(pts)} points, reps {[p[2] for p in pts]} (expected 7 x 3)")
                gt, _ = model([p[0] for p in pts], [p[1] for p in pts])
                ct, _ = model([p[0] for p in cpts], [p[1] for p in cpts], flat=key[0] in ("stateless", "compute"))
                md.append(f"| {bloom} | {key[0]} | {gt} | {ct} | {', '.join(f'{p[0]}:{p[2]}' for p in pts)} | {max(p[3] for p in pts):.3f} |")
        # ratios at each dot count, bloom on; phases and boss
        md.append("\n### Method ratios (GPU p50, medians): stateless / baseline\n")
        md.append("bounds = [min stateless / max baseline, max stateless / min baseline] over the 3 repeats of each.\n")
        md.append("| scene | dots | stateless ms | compute ms | cpu all ms | cpu x1 ms | stateless/compute | s/c bounds | stateless/cpu all | s/ca bounds | order-0 reps s/c/ca |")
        md.append("|---|---:|---:|---:|---:|---:|---:|---|---:|---|---|")
        med = medians(e2, "gpuP50")
        n0 = {}
        for r in e2:   # DA-20261201-1 F2: how many of a cell's repeats ran first in their launch
            if r.get("order") == "0":
                n0[(r["_m"], r["phase"], r["shape"], r["dots"], r["bloom"])] = n0.get((r["_m"], r["phase"], r["shape"], r["dots"], r["bloom"]), 0) + 1
        cells = {}
        for r in e2:   # DA-20261201-1 F15: the repeats behind each ratio cell, for [min, max] bounds
            if fnum(r["dotSize"]) == "0.034" and fnum(r["resScale"]) == "1":
                cells.setdefault((r["_m"], r["phase"], r["shape"], r["dots"], r["bloom"]), []).append(float(r["gpuP50"]))
        def bounds(m1, m2, ph, sh, d):
            a, b = cells.get((m1, ph, sh, str(d), "1")), cells.get((m2, ph, sh, str(d), "1"))
            return f"{min(a) / max(b):.2f}-{max(a) / min(b):.2f}" if a and b else "-"
        def look(m, phase, shape, dots, bloom="1"):
            hits = []
            for k, (v, n, sp) in med.items():
                d = dict(zip(CFG[2:] + ["_m", "_sub"], k))
                if d["_m"] == m and d["phase"] == phase and d["shape"] == shape and d["dots"] == str(dots) and d["bloom"] == bloom \
                        and fnum(d["dotSize"]) == "0.034" and fnum(d["resScale"]) == "1":
                    hits.append((v, n))
            if len(hits) > 1:
                sys.exit(f"{dev}: {m} {phase} {shape} {dots}: {len(hits)} matching configs (F5: must be unique)")
            if hits and hits[0][1] != 3:
                checks.append(f"{dev}: ratio cell {m} {phase} {shape} {dots}: {hits[0][1]} repeats (expected 3)")
            return hits[0][0] if hits else None
        cpuall = sorted({r["_m"] for r in e2 if r["_m"].startswith("cpu x") and r["_m"] != "cpu x1"})
        if len(cpuall) != 1:   # F6: the all-core thread count must be one value per device
            sys.exit(f"{dev}: all-core cpu launches report thread counts {cpuall}")
        cpuall = cpuall[0] if cpuall else "cpu x?"
        scenes = [(ph, sh, d) for ph, sh in (("flow", "ring"), ("assemble", "ring"), ("death", "ring"), ("flow", "mandala"))
                  for d in sorted({int(r["dots"]) for r in e2 if r["phase"] == ph and r["shape"] == sh})]   # F4: shape filtered
        for ph, sh in (("assemble", "ring"), ("death", "ring"), ("flow", "mandala")):
            if not any(x[:2] == (ph, sh) for x in scenes):
                checks.append(f"{dev}: no {ph} {sh} data in e2")
        for ph, sh, d in scenes:
            s, c, ca, c1 = (look(m, ph, sh, d) for m in ("stateless", "compute", cpuall, "cpu x1"))
            f = lambda v: f"{v:.2f}" if v is not None else "-"
            rr = lambda x, y: f"{x / y:.2f}" if x and y else "-"
            o0 = "/".join(str(n0.get((m, ph, sh, str(d), "1"), 0)) for m in ("stateless", "compute", cpuall))
            md.append(f"| {ph} {sh} | {d} | {f(s)} | {f(c)} | {f(ca)} | {f(c1)} | {rr(s, c)} | {bounds('stateless', 'compute', ph, sh, d)} | {rr(s, ca)} | {bounds('stateless', cpuall, ph, sh, d)} | {o0} |")
        # Table 2 / 4 from evaluation 1 (x6p: full grid; others: e1t local)
        ge1 = curves(e1, "gpuP50")
        md.append(f"\n### Evaluation 1 ({e1part}): stateless ring flow, GPU time per frame\n")
        md.append("| dot size | res | bloom | entities | full range | local 2,001-20,001 |")
        md.append("|---:|---:|---|---:|---|---|")
        for key in sorted(k for k in ge1 if k[1] == "flow" and k[3] == "101" and k[8] != "e1ent"):
            pts = ge1[key]
            full, _ = model([p[0] for p in pts], [p[1] for p in pts]) if max(p[0] for p in pts) > 20001 else ("-", None)   # F7
            loc = [p for p in pts if p[0] <= 20001]
            lt, _ = model([p[0] for p in loc], [p[1] for p in loc]) if len(loc) >= 3 else ("-", None)
            md.append(f"| {key[4]} | {key[5]} | {key[6]} | {key[3]} | {full} | {lt} |")
        ent = sorted((int(k[3]), p[1]) for k, pts in ge1.items() if k[8] == "e1ent" for p in pts)   # F3: the entity sweep's own launches only
        if len(ent) > 1:
            md.append("\n### Entity sweep: 40,000 dots over N entities (+ player), dot size 0.034, full resolution, bloom on\n")
            md.append("| entities | GPU p50 ms |"); md.append("|---:|---:|")
            for n, v in sorted(ent): md.append(f"| {n} | {v:.2f} |")
            vs = [v for n, v in ent]
            md.append(f"\nspread: {min(vs):.2f}-{max(vs):.2f} ms ({(max(vs) / min(vs) - 1) * 100:.0f} %)")
        md.append("")
    (out / ("costmodels_order0dropped.md" if a.drop_order0 else "costmodels.md")).write_text("\n".join(md) + "\n")
    (out / ("checks_order0dropped.md" if a.drop_order0 else "checks.md")).write_text("# Android data checks\n\n" + "\n".join(f"- {c}" for c in checks) + "\n")
    print("\n".join(md)); print("\n".join(checks))


if __name__ == "__main__":
    main()
