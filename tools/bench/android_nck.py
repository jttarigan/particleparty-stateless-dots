#!/usr/bin/env python3
"""x6p compression check (RE round 2 N1; plan docs/cc/plan_nck_20261202.md).

Reads the newest results/android/series-*-x6p-nck series (or the folder given): ring flow, dots 2,001..102,401,
bloom 1/0, methods stateless / compute / cpu (all cores), arms def (driver default = the evaluation 2 path) and off
(--compression off), 3 process repeats.

Validity (the evaluation 2 rules of android_analysis.load, plus):
  - the launch's APK md5 equals the one the series log says it wanted (the new build), not only the old timing APK;
  - every launch has all 14 configs (7 dot counts x bloom 1/0);
  - off arm: every per-run CSV header has "# compression off" and every render target in it reports flags=0x4
    (VK_IMAGE_COMPRESSION_DISABLED_EXT); def arm: no compression line (the extension was not enabled);
  - stateHash equal to the x6p evaluation 2 hash of the same simulation config.
Any failed check excludes the whole launch. Output -> docs/data/android/nck_x6p.md:
  GPU p50 per method, arm, bloom and dot count (median of repeats, min-max); the stateless / compute ratio per arm and
  dot count with repeat bounds; off / def per method; cost models (android_analysis.model, OLS over the 7 dot counts);
  the same numbers from the evaluation 2 (11-28 charging session) and evaluation 1 (11-28 full-charge session) series
  for comparison; battery level and temperature at the start of each launch.

  python3 tools/bench/android_nck.py [series folder]
"""
import pathlib
import re
import statistics
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import android_analysis as A  # noqa: E402

OUT = A.ROOT / "docs/data/android/nck_x6p.md"
DOTS = [2001, 5001, 10001, 20001, 40001, 80001, 102401]
METHODS = ["stateless", "compute", "cpu x8"]


def main():
    ser = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else (sorted(A.RES.glob("series-*-x6p-nck")) or [None])[-1]
    if ser is None or not (ser / "launches.csv").exists():
        sys.exit("no x6p nck series")
    m = re.search(r"apk: want \S+ ([0-9a-f]{32})", (ser / "run.log").read_text(errors="replace"))
    if not m:
        sys.exit("series log has no 'apk: want' line")
    want = m.group(1)
    A.DATA["x6p"]["nck"] = [ser.name]
    orig_md5 = A.TIMING_MD5["x6p"]
    A.TIMING_MD5["x6p"] = {want}   # only the new build counts for this part
    checks = []
    rows = A.load("x6p", "nck", False, checks)
    A.TIMING_MD5["x6p"] = orig_md5
    e2 = [r for r in A.load("x6p", "e2", False, []) if r["phase"] == "flow" and r["shape"] == "ring"]
    e1 = [r for r in A.load("x6p", "e1", False, []) if r["phase"] == "flow" and r["dotSize"] == "0.034" and r["resScale"] == "1"
          and r["_sub"] == "e1flow"]
    ref = {}
    for r in e2:
        ref.setdefault(tuple(r[c] for c in A.SIM), set()).add(r["stateHash"])

    by_launch = {}
    for r in rows:
        by_launch.setdefault(r["_label"], []).append(r)
    good = []
    for label, rs in by_launch.items():
        arm = "off" if "-off-" in label else "def" if "-def-" in label else None
        bad = []
        if arm is None:
            bad.append("no arm in label")
        if sorted((int(r["dots"]), r["bloom"]) for r in rs) != sorted((d, b) for d in DOTS for b in ("1", "0")):
            bad.append(f"configs {len(rs)} != 14")
        folder = A.RES / next(x for x in (ser / "launches.csv").read_text().splitlines() if x.startswith(label + ",")).split(",")[1]
        for r in rs:
            k = tuple(r[c] for c in A.SIM)
            if k not in ref:
                bad.append(f"dots {r['dots']}: no e2 reference hash")
            elif r["stateHash"] not in ref[k]:
                bad.append(f"dots {r['dots']}: stateHash")
            head = (folder / f"{r['label']}_{r['run']}.csv").read_text(errors="replace").split("\npass,", 1)[0]
            cl = [l for l in head.splitlines() if l.startswith("# compression")]
            if arm == "off":
                if len(cl) != 1 or not cl[0].startswith("# compression off "):
                    bad.append(f"run {r['run']}: no '# compression off' line")
                else:
                    # F2: every target entry must parse and be disabled; exactly the five bench targets
                    ents = [e.strip() for e in cl[0][len("# compression off "):].split(";") if e.strip()]
                    fl = [re.fullmatch(r"(\w+) \d+x\d+ fmt\d+ flags=(\S+) fixed=\S+", e) for e in ents]
                    if (any(f is None for f in fl) or sorted(f.group(1) for f in fl) != ["half", "hdr", "out", "qa", "qb"]
                            or any(f.group(2) != "0x4" for f in fl)):
                        bad.append(f"run {r['run']}: targets not all disabled ({cl[0][18:120]})")
            elif cl:
                bad.append(f"run {r['run']}: compression line in the def arm")
        if bad:
            checks.append(f"{label}: EXCLUDED ({'; '.join(sorted(set(bad))[:4])})")
            continue
        for r in rs:
            r["_arm"] = arm
            good.append(r)
    if not good:
        sys.exit("no valid launches:\n" + "\n".join(checks))

    def cell(src, m, d, b, arm=None, stat="gpuP50"):
        return [float(r[stat]) for r in src if r["_m"] == m and int(r["dots"]) == d and r["bloom"] == b
                and (arm is None or r.get("_arm") == arm)]

    md = ["# x6p compression check (RE round 2 N1)", "",
          f"Generated by tools/bench/android_nck.py from {ser.name} (APK md5 {want}). GPU p50 ms per frame, median of the "
          "valid process repeats [min-max]; ring flow, dot size 0.034, 1170 x 2532 offscreen. def = driver default "
          "(the evaluation 2 path), off = --compression off (every render target VK_IMAGE_COMPRESSION_DISABLED). "
          "e2 = evaluation 2 series 11-28 (battery charging 44-93 %), e1 = evaluation 1 series 11-28 (stateless only, full charge).", ""]
    for b in ("1", "0"):
        md += [f"## Bloom {b}", "", "| method | arm | " + " | ".join(f"{d:,}" for d in DOTS) + " | model (OLS, 7 points) |",
               "|---|---|" + "---:|" * len(DOTS) + "---|"]
        for m_ in METHODS:
            for arm, src in (("def", good), ("off", good), ("e2", e2), ("e1", e1)):
                if arm == "e1" and m_ != "stateless":
                    continue
                vals = [cell(src, m_, d, b, arm if arm in ("def", "off") else None) for d in DOTS]
                if not any(vals):
                    continue
                cs = [f"{statistics.median(v):.2f} [{min(v):.2f}-{max(v):.2f}]" if v else "-" for v in vals]
                xs = [d for d, v in zip(DOTS, vals) if v]; ys = [statistics.median(v) for v in vals if v]
                mtxt, _ = A.model(xs, ys)
                md.append(f"| {m_} | {arm} | " + " | ".join(cs) + f" | {mtxt} |")
        md += ["", f"Stateless / compute (bloom {b}): median ratio [min stateless / max compute, max / min]", "",
               "| arm | " + " | ".join(f"{d:,}" for d in DOTS) + " |", "|---|" + "---:|" * len(DOTS)]
        for arm, src in (("def", good), ("off", good), ("e2", e2)):
            cs = []
            for d in DOTS:
                s_ = cell(src, "stateless", d, b, arm if arm != "e2" else None); c_ = cell(src, "compute", d, b, arm if arm != "e2" else None)
                cs.append(f"{statistics.median(s_) / statistics.median(c_):.2f} [{min(s_) / max(c_):.2f}-{max(s_) / min(c_):.2f}]" if s_ and c_ else "-")
            md.append(f"| {arm} | " + " | ".join(cs) + " |")
        md += ["", f"Off / def per method (bloom {b}): ratio of medians", "", "| method | " + " | ".join(f"{d:,}" for d in DOTS) + " |",
               "|---|" + "---:|" * len(DOTS)]
        for m_ in METHODS:
            cs = []
            for d in DOTS:
                o, f_ = cell(good, m_, d, b, "off"), cell(good, m_, d, b, "def")
                cs.append(f"{statistics.median(o) / statistics.median(f_):.2f}" if o and f_ else "-")
            md.append(f"| {m_} | " + " | ".join(cs) + " |")
        md.append("")
    # F4: numeric battery levels at each launch's first run (order 0); F5: against the planned launches
    lv = sorted(round(float(m_.group(1)) * (100 if float(m_.group(1)) <= 1 else 1)) for r in good if r.get("order") == "0"
                                      for m_ in [re.search(r"battery=([\d.]+)", r["powerStart"])] if m_)
    planned = sum(1 for x in (ser / "launches.csv").read_text().splitlines()[1:] if x.strip())
    md += ["## Conditions and checks", "", f"- valid launches: {len({r['_label'] for r in good})} of {planned} planned ({len(by_launch)} loaded)",
           f"- battery at the start of each launch: {lv[0]}-{lv[-1]} %" if lv else "- battery: not read"]
    for m_ in METHODS:
        for arm in ("def", "off"):
            n = len({r["_label"] for r in good if r["_m"] == m_ and r["_arm"] == arm})
            if n < 3:
                md.insert(2, f"**WARNING: {m_} {arm} has {n} of 3 valid repeats.**\n")
    temps = [float(x) for r in good for x in re.findall(r"tempC=([\d.]+)", r["powerStart"] + " " + r.get("powerEnd", ""))]
    if temps:
        md.append(f"- battery temperature over all runs: {min(temps):.1f}-{max(temps):.1f} °C")
    md += [f"- {c}" for c in checks] or ["- no exclusions"]
    OUT.write_text("\n".join(md) + "\n")
    print("\n".join(md))


if __name__ == "__main__":
    main()
