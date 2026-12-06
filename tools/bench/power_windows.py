#!/usr/bin/env python3
"""Effective clocks and power per sweep window from a powermetrics capture (Mac-measured runs, LAB.md).

  tools/bench/power_windows.py results/bench/<stamp>-<tag>-power [--out docs/data/eval2_m5_power.md]

Reads powermetrics.plist (cpu_power,gpu_power samplers, records separated by NUL) and windows.csv (label, start/end
epoch, status) from the power directory written by mac_eval2.sh. For every window with status ok it takes the samples
that fall inside it and reports medians of, per cluster (S = performance, E = efficiency): the summed activity of its
cores (1.0 = one core fully busy) and their activity-weighted frequency (the effective clock the work ran at; one
busy thread migrates between S cores, so no single core shows it); the GPU frequency (powermetrics reports it in MHz
under freq_hz) and active share (sum of the used ratios of its DVFM states; its idle_ratio reads 0 throughout on the
M5); and CPU, GPU and combined power. A 60-s idle reference before the first window is added when the capture has one.
"""
import argparse, calendar, csv, pathlib, plistlib, statistics, time

def samples(path):
    out = []
    for rec in open(path, "rb").read().split(b"\0"):
        if not rec.strip():
            continue
        d = plistlib.loads(rec)
        ts = d["timestamp"]
        t = calendar.timegm(ts.utctimetuple()) if hasattr(ts, "utctimetuple") else calendar.timegm(time.strptime(str(ts), "%Y-%m-%d %H:%M:%S"))
        p = d["processor"]
        r = {"t": t + d["elapsed_ns"] / 2e9}     # middle of the sample
        for cl in p["clusters"]:
            k = cl["name"][0]
            act = [(1 - c["idle_ratio"], c["freq_hz"]) for c in cl["cpus"]]
            a = sum(x for x, _ in act)
            r[k + "_act"] = a
            r[k + "_mhz"] = sum(x * f for x, f in act) / a / 1e6 if a > 0 else float("nan")
        g = d.get("gpu", {})
        r["gpu_mhz"] = g.get("freq_hz", 0)
        r["gpu_act"] = sum(st.get("used_ratio", 0) for st in g.get("dvfm_states", []))
        r["cpu_mw"], r["gpu_mw"], r["all_mw"] = p.get("cpu_power", 0), p.get("gpu_power", 0), p.get("combined_power", 0)
        out.append(r)
    return out

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dir")
    ap.add_argument("--out")
    a = ap.parse_args()
    d = pathlib.Path(a.dir)
    ss = samples(d / "powermetrics.plist")
    wins = [w for w in csv.DictReader(open(d / "windows.csv")) if w["status"] == "ok"]
    first = min(int(w["start_epoch"]) for w in wins)
    rows = [("idle before first window", first - 60, first - 2)] if ss and ss[0]["t"] < first - 30 else []
    rows += [(w["label"], int(w["start_epoch"]), int(w["end_epoch"])) for w in wins]
    med = lambda xs: statistics.median(xs) if xs else float("nan")
    out = ["# Effective clocks and power per sweep window\n",
           f"Source: `{d}/powermetrics.plist` ({len(ss)} samples, mean spacing {(ss[-1]['t'] - ss[0]['t']) / max(len(ss) - 1, 1) * 1000:.0f} ms over the capture) and `windows.csv`. Medians over the samples inside",
           "each window (which includes app launches and warm-ups). act = summed core activity (1.0 = one core busy),",
           "MHz = activity-weighted frequency of that cluster's cores, GPU act = share of the sample the GPU was clocked up.\n",
           "| window | samples | S act | S MHz | E act | E MHz | GPU MHz | GPU act | CPU mW | GPU mW | combined mW |",
           "|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|"]
    f = lambda w, k, n=0: f"{med([s[k] for s in w if s[k] == s[k]]):.{n}f}"
    for label, t0, t1 in rows:
        w = [s for s in ss if t0 <= s["t"] <= t1]
        out.append(f"| {label} | {len(w)} | {f(w,'S_act',2)} | {f(w,'S_mhz')} | {f(w,'E_act',2)} | {f(w,'E_mhz')} | "
                   f"{f(w,'gpu_mhz')} | {f(w,'gpu_act',2)} | {f(w,'cpu_mw')} | {f(w,'gpu_mw')} | {f(w,'all_mw')} |")
    text = "\n".join(out) + "\n"
    if a.out:
        pathlib.Path(a.out).write_text(text); print(f"written {a.out}")
    print(text)

if __name__ == "__main__":
    main()
