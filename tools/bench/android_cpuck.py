#!/usr/bin/env python3
"""a56 CPU-baseline check (RE round 2, R2-06; plan docs/cc/plan_cpuck_20261201.md, CC-20261201-5).

Reads the newest results/android/series-*-a56ck-cpuck series: arms map1 / heap1 / pin1 / heappin1 (1 thread) and
map8 / heap8 (all cores), 3 process repeats, flow ring, 101 entities, bloom 1, 4 dot counts. Validity per launch:
status ok; per config: gpuValid 1, stateHash equal to the e2 hash of the same config, threads 1 for *1 arms and the
all-core count for *8 arms, cpusSeen nonzero and exactly 0x80 for pinned arms. Output: CPU p50 per arm and dot count
(median of the repeats, min-max), the per-dot slope (OLS on the medians, with its standard error), the ratios heap/map
and pin/map with repeat bounds, and the CPUs that ran the integration. -> docs/data/android/cpuck_a56.md

  python3 tools/bench/android_cpuck.py [series folder]
"""
import csv
import glob
import pathlib
import re
import statistics
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
RES = ROOT / "results/android"
OUT = ROOT / "docs/data/android/cpuck_a56.md"
ARMS = ["map1", "heap1", "pin1", "heappin1", "map8", "heap8", "map1b", "heapall1", "heapall8"]
PIN_MASK = 0x80


def e2_hashes():
    """(phase, shape, dots) -> stateHash from the valid a56 e2 launches (newest e2 series; ok launches, gpuValid 1)."""
    h = {}
    ser = sorted(RES.glob("series-*-a56-e2"))
    if not ser:
        sys.exit("no a56 e2 series for the reference hashes")
    for L in csv.DictReader(open(ser[-1] / "launches.csv", newline="")):
        if L["status"] != "ok" or "-flow-" not in L["label"]:
            continue
        for r in csv.DictReader(open(RES / L["runid"] / "summary.csv", newline="")):
            if r["gpuValid"] == "1" and r["stateHash"]:
                h.setdefault((r["phase"], r["shape"], r["dots"]), set()).add(r["stateHash"])
    if not h:
        sys.exit("no reference hashes")
    return h


def fit(xs, ys):
    n = len(xs); mx = sum(xs) / n; my = sum(ys) / n
    sxx = sum((x - mx) ** 2 for x in xs)
    b = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sxx
    a = my - b * mx
    res = [y - (a + b * x) for x, y in zip(xs, ys)]
    se = (sum(r * r for r in res) / (n - 2) / sxx) ** 0.5 if n > 2 else float("nan")
    sst = sum((y - my) ** 2 for y in ys)
    r2 = 1 - sum(r * r for r in res) / sst if sst > 0 else float("nan")
    return a, b, se, r2


def main():
    series_list = [pathlib.Path(a) for a in sys.argv[1:]] or [x for x in (sorted(RES.glob("series-*-a56ck-cpuck"))[-1:] + sorted(RES.glob("series-*-a56ck-cpuck2"))[-1:])]  # F3: newest of each part
    ref = e2_hashes()
    rows, problems, cpus = [], [], {}
    for series in series_list:
     for L in csv.DictReader(open(series / "launches.csv", newline="")):
        if L["status"] != "ok":   # F3: status first (an interrupted row has label "none")
            problems.append(f"{L['label']}: launch {L['status']} (excluded)")
            continue
        m = re.match(r".*-cpuck-(\w+)-r(\d)$", L["label"])
        if not m:
            sys.exit(f"bad label {L['label']}")
        arm, rep = m.group(1), int(m.group(2))
        if series.name.endswith("cpuck2") and arm == "map1":
            arm = "map1b"
        folder = RES / L["runid"]
        notes = (folder / "notes.txt").read_text() if (folder / "notes.txt").exists() else ""
        st = (folder / "status_final.txt").read_text().strip() if (folder / "status_final.txt").exists() else ""
        if "WARNING" in notes or not st.startswith("done"):
            problems.append(f"{L['label']}: {notes.strip() or st or 'no status'} (excluded)")
            continue
        srows = list(csv.DictReader(open(folder / "summary.csv", newline="")))
        launch_rows, bad_launch = [], []
        if sorted(int(r["dots"]) for r in srows) != [2020, 10100, 40400, 103424] and sorted(int(r["dots"]) for r in srows) != [2001, 10001, 40001, 102401]:
            bad_launch.append(f"dot counts {sorted(r['dots'] for r in srows)}")
        for r in srows:
            head = (folder / f"{r['label']}_{r['run']}.csv").read_text().split("\npass,", 1)[0]
            mm = re.search(r"# cpuHeap (\d) cpuPin (-?\d+) cpusSeen 0x([0-9a-f]+)", head)
            if not mm:
                sys.exit(f"{folder.name} run {r['run']}: no cpusSeen line")
            heap, pin, seen = int(mm.group(1)), int(mm.group(2)), int(mm.group(3), 16)
            bad = []
            if r["gpuValid"] != "1": bad.append("gpuValid")
            key = (r["phase"], r["shape"], r["dots"])
            if key not in ref: bad.append("no e2 reference hash")
            elif r["stateHash"] not in ref[key]: bad.append("stateHash")
            if heap != (2 if arm.startswith("heapall") else 1 if arm.startswith("heap") else 0): bad.append(f"cpuHeap {heap}")
            if arm.rstrip("b").endswith("1") and r["threads"] != "1": bad.append("threads")
            if arm.endswith("8") and r["threads"] != "8": bad.append(f"threads {r['threads']}")
            if seen == 0: bad.append("cpusSeen 0")
            if "pin" in arm and (pin != 7 or seen != PIN_MASK): bad.append(f"pin {pin} seen {seen:#x}")
            if "pin" not in arm and pin != -1: bad.append(f"pin {pin}")
            if bad:
                bad_launch.append(f"dots {r['dots']}: {', '.join(bad)}")
            launch_rows.append(({"arm": arm, "rep": rep, "dots": int(r["dots"]), "cpu": float(r["cpuP50"]), "gpu": float(r["gpuP50"]),
                                 "threads": r["threads"], "order": r["order"], "power": r["powerStart"]}, seen))
        if bad_launch:   # F4: any bad config invalidates the whole launch (plan)
            problems.append(f"{L['label']}: {'; '.join(bad_launch)} (launch excluded)")
            continue
        for row, seen in launch_rows:
            cpus.setdefault(arm, 0); cpus[arm] |= seen
            rows.append(row)
    if not rows:
        sys.exit("no valid rows")   # F6
    dots = sorted({r["dots"] for r in rows})
    cell = lambda a, d: [r for r in rows if r["arm"] == a and r["dots"] == d]
    md = ["# a56 CPU-baseline check (RE round 2, R2-06)", "",
          f"Generated by tools/bench/android_cpuck.py from {', '.join(x.name for x in series_list)}. CPU p50 ms per frame (encode + integration; heap arms "
          "also include the copy into the mapped buffer), median of the valid process repeats (min-max in brackets). Slope: OLS "
          "on the medians over the dot counts, ns per dot ± standard error.", "",
          "| arm | threads | " + " | ".join(f"{d:,} dots" for d in dots) + " | slope ns/dot (R²) | CPUs seen |",
          "|---|---|" + "---:|" * len(dots) + "---:|---|"]
    med = {}
    for a in ARMS:
        cs = []
        for d in dots:
            v = [r["cpu"] for r in cell(a, d)]
            if v:
                med[(a, d)] = statistics.median(v)
                cs.append(f"{statistics.median(v):.2f} [{min(v):.2f}-{max(v):.2f}] n{len(v)}")
            else:
                cs.append("-")
        pts = [(d, med[(a, d)]) for d in dots if (a, d) in med]
        sl = "-"
        if len(pts) == len(dots) == 4:
            _, b, se, r2 = fit([p[0] for p in pts], [p[1] for p in pts])
            sl = f"{b * 1e6:.1f} ± {se * 1e6:.1f} ({r2:.3f})"
        th = sorted({r["threads"] for r in rows if r["arm"] == a})
        seen = cpus.get(a, 0)
        md.append(f"| {a} | {','.join(th) or '-'} | " + " | ".join(cs) + f" | {sl} | {','.join(str(i) for i in range(64) if seen >> i & 1) or '-'} |")
    md += ["", "Ratios at each dot count: median ratio of the medians, with repeat bounds [min arm / max control, max arm / min control].", "",
           "| ratio | " + " | ".join(f"{d:,}" for d in dots) + " |", "|---|" + "---:|" * len(dots)]
    for a, c in (("heapall1", "map1b"), ("heapall8", "map8"), ("map1b", "map1"), ("heap1", "map1"), ("pin1", "map1"), ("heappin1", "map1"), ("heappin1", "heap1"), ("heap8", "map8"), ("map1", "map8"), ("heap1", "heap8")):
        cs = []
        for d in dots:
            x, y = [r["cpu"] for r in cell(a, d)], [r["cpu"] for r in cell(c, d)]
            cs.append(f"{statistics.median(x) / statistics.median(y):.2f} [{min(x) / max(y):.2f}-{max(x) / min(y):.2f}]" if x and y else "-")
        md.append(f"| {a} / {c} | " + " | ".join(cs) + " |")
    md += ["", "GPU p50 ms per frame (median of repeats), for reference:", "", "| arm | " + " | ".join(f"{d:,}" for d in dots) + " |",
           "|---|" + "---:|" * len(dots)]
    for a in ARMS:
        md.append(f"| {a} | " + " | ".join(f"{statistics.median([r['gpu'] for r in cell(a, d)]):.2f}" if cell(a, d) else "-" for d in dots) + " |")
    md += ["", "Exclusions and checks:", ""] + ([f"- {p}" for p in problems] or ["- none: every launch ok, every config valid"])
    pw = sorted({r['power'] for r in rows}, key=lambda x: float(re.match(r"[\d.]+", x).group()) if re.match(r"[\d.]+", x) else -1)
    md += [f"- power at the start of each launch: {pw[0]} ... {pw[-1]}"]
    OUT.write_text("\n".join(md) + "\n")
    print("\n".join(md))


if __name__ == "__main__":
    main()
