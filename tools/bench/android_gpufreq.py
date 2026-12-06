#!/usr/bin/env python3
"""GPU clock during each measured configuration (x6p e2, Perfetto power/gpu_frequency), DA-20261201-1 follow-up.

Reads each launch's pp_<runid>.pftrace (Perfetto, no root: ftrace power/gpu_frequency + cpu_frequency) with a small
stdlib protobuf reader, maps the boot-time ftrace stamps to UTC with the trace's clock snapshot, and gives, per config
row of summary.csv, the time-weighted mean GPU clock and the share of time at the top step inside the measured window.
Window (DA-20261201-1 F5): the app logs "run i/N (#k) ..." to logcat right after config k's last frame; logcat's
device-local stamp (ms resolution, phone clock UTC+7, checked against summary.csv utc to the second) is the window end,
and the window is [end - frames * passes * wallMsPerFrame, end]. The GPU clock in force at the window start is the
last gpu_frequency event before it (carried forward).
Untimed analysis of existing traces; no device. Output: docs/data/android/gpufreq_x6p.md (+ .csv).

  python3 tools/bench/android_gpufreq.py
"""
import bisect
import re
import collections
import csv
import datetime
import pathlib
import statistics
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1].parent
RES = ROOT / "results/android"
SERIES = "series-20261128T100321Z-x6p-e2"
OUT = ROOT / "docs/data/android"
GPU_EVENT, CPU_EVENT = 332, 11          # FtraceEvent oneof field numbers (gpu_frequency, cpu_frequency), checked on a trace
REALTIME, BOOTTIME = 1, 6               # BuiltinClock ids in ClockSnapshot


def varint(b, i):
    r = s = 0
    while True:
        c = b[i]; i += 1; r |= (c & 0x7f) << s; s += 7
        if c < 0x80:
            return r, i


def fields(b):
    i = 0
    while i < len(b):
        k, i = varint(b, i); f, t = k >> 3, k & 7
        if t == 0:
            v, i = varint(b, i)
        elif t == 1:
            v = b[i:i + 8]; i += 8
        elif t == 5:
            v = b[i:i + 4]; i += 4
        elif t == 2:
            n, i = varint(b, i); v = b[i:i + n]; i += n
        else:
            raise ValueError(f"wire type {t}")
        yield f, t, v


def read_trace(path):
    """-> (gpu [(boot ns, kHz)] sorted, boot->realtime offset ns)."""
    b = path.read_bytes()
    gpu, offsets = [], []
    for f, t, pkt in fields(b):
        if f != 1:
            continue
        for pf, pt, pv in fields(pkt):
            if pf == 6 and pt == 2:     # clock_snapshot
                clk = {}
                for cf, ct, cv in fields(pv):
                    if cf == 1 and ct == 2:
                        d = {a: c for a, _, c in fields(cv)}
                        clk[d.get(1)] = d.get(2)
                if REALTIME in clk and BOOTTIME in clk:
                    offsets.append(clk[REALTIME] - clk[BOOTTIME])
            elif pf == 1 and pt == 2:   # ftrace bundle
                for bf, bt, bv in fields(pv):
                    if bf != 2 or bt != 2:
                        continue
                    ts, ev = None, None
                    for ef, et, evv in fields(bv):
                        if ef == 1:
                            ts = evv
                        elif ef == GPU_EVENT and et == 2:
                            ev = {a: c for a, _, c in fields(evv)}
                    if ev is not None and ts is not None and ev.get(1, 0) == 0:
                        gpu.append((ts, ev.get(2, 0)))
    if not offsets:
        sys.exit(f"{path.name}: no clock snapshot with realtime + boottime")
    if max(offsets) - min(offsets) > 50_000_000:
        sys.exit(f"{path.name}: clock snapshots disagree by {(max(offsets) - min(offsets)) / 1e6:.0f} ms")
    return sorted(gpu), statistics.median(offsets)


def window_stats(gpu, t0, t1):
    """Time-weighted mean kHz and share at the trace's top step over [t0, t1] (boot ns); None if no event before t0."""
    ts = [g[0] for g in gpu]
    i = bisect.bisect_right(ts, t0) - 1
    if i < 0:
        return None
    top = max(g[1] for g in gpu)
    cur, t, acc, at_top = gpu[i][1], t0, 0.0, 0.0
    for j in range(i + 1, len(gpu)):
        if gpu[j][0] >= t1:
            break
        acc += cur * (gpu[j][0] - t); at_top += (gpu[j][0] - t) if cur == top else 0
        t, cur = gpu[j][0], gpu[j][1]
    acc += cur * (t1 - t); at_top += (t1 - t) if cur == top else 0
    return acc / (t1 - t0), at_top / (t1 - t0), top


def main():
    rows = []
    lc = RES / SERIES / "launches.csv"
    for L in csv.DictReader(open(lc, newline="")):
        if L["status"] != "ok":
            continue
        folder = RES / L["runid"]
        tr = list(folder.glob("pp_*.pftrace"))
        if len(tr) != 1:
            sys.exit(f"{folder.name}: {len(tr)} traces")
        gpu, off = read_trace(tr[0])
        ends = {}
        for ln in (folder / "logcat.txt").read_text(errors="replace").splitlines():
            m = re.match(r"(\d\d)-(\d\d) (\d\d):(\d\d):(\d\d)\.(\d{3}) .*ParticleParty: run +\d+/\d+ \(#(\d+)\)", ln)
            if m:
                mo, d, h, mi, se, ms, k = (int(x) for x in m.groups())
                loc = datetime.datetime(int(L["runid"][:4]), mo, d, h, mi, se, ms * 1000, tzinfo=datetime.timezone(datetime.timedelta(hours=7)))
                ends[str(k)] = loc.timestamp()
        if len(gpu) < 2:
            sys.exit(f"{folder.name}: {len(gpu)} gpu_frequency events")
        for r in csv.DictReader(open(folder / "summary.csv", newline="")):
            utc = datetime.datetime.strptime(r["utc"], "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=datetime.timezone.utc).timestamp()
            if r["run"] not in ends or not 0 <= ends[r["run"]] - utc < 1.0:
                sys.exit(f"{folder.name} run {r['run']}: logcat end stamp missing or not within 1 s of summary utc")
            end_ns = int(ends[r["run"]] * 1e9) - off
            dur_ns = int(float(r["frames"]) * float(r["passes"]) * float(r["wallMsPerFrame"]) * 1e6)
            st = window_stats(gpu, end_ns - dur_ns, end_ns)
            if st is None:
                sys.exit(f"{folder.name} run {r['run']}: window before the first gpu_frequency event")
            m = "cpu x1" if r["method"] == "cpu" and r["threads"] == "1" else (f"cpu x{r['threads']}" if r["method"] == "cpu" else r["method"])
            rows.append({"label": L["label"], "method": m, "phase": r["phase"], "shape": r["shape"], "dots": int(r["dots"]),
                         "bloom": r["bloom"], "order": r["order"], "gpuP50": float(r["gpuP50"]), "window_s": dur_ns / 1e9,
                         "mhz": st[0] / 1000, "top_share": st[1], "top_mhz": st[2] / 1000})
    OUT.mkdir(parents=True, exist_ok=True)
    with open(OUT / "gpufreq_x6p.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0])); w.writeheader(); w.writerows(rows)
    g = collections.defaultdict(list)
    for r in rows:
        g[(r["phase"], r["shape"], r["bloom"], r["method"], r["dots"])].append(r)
    tops = sorted({r["top_mhz"] for r in rows})
    md = ["# x6p GPU clock per measured configuration (e2, Perfetto power/gpu_frequency)", "",
          "Generated by tools/bench/android_gpufreq.py from " + SERIES + ". Time-weighted mean GPU clock (MHz) inside the "
          "measured window (window end from the app's logcat line after each config, ms resolution) and the share of that window at the "
          f"trace's top step ({', '.join(f'{t:.0f}' for t in tops)} MHz); medians over the 3 process repeats.", "",
          "| scene | bloom | method | dots | GPU p50 ms | mean GPU MHz | share at top step | window s |",
          "|---|---|---|---:|---:|---:|---:|---:|"]
    for k in sorted(g, key=lambda k: (k[0] != "flow" or k[1] != "ring", k[0], k[1], k[2] != "1", k[3], k[4])):
        rs = g[k]
        md.append(f"| {k[0]} {k[1]} | {k[2]} | {k[3]} | {k[4]} | {statistics.median(x['gpuP50'] for x in rs):.2f} | "
                  f"{statistics.median(x['mhz'] for x in rs):.0f} | {statistics.median(x['top_share'] for x in rs):.2f} | "
                  f"{statistics.median(x['window_s'] for x in rs):.1f} |")
    (OUT / "gpufreq_x6p.md").write_text("\n".join(md) + "\n")
    print("\n".join(md))


if __name__ == "__main__":
    main()
