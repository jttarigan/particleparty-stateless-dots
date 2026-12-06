#!/usr/bin/env python3
"""Eval 3 equivalence check: Android (Vulkan) captures against Mac (Metal) captures of the same configuration.

For every Android capture launch of one device tag (results/android/<runid>-<TAG>-cap-* and -fld-*), renders the Mac
reference with the Release Mac app (same arguments minus --validate; deterministic, untimed, so the Mac need not be
quiet), then reports per capture:
  scenes (cap-*)  stateHash equal, mean |diff| / 255, % pixels with any channel diff > 2, lit IoU (max channel > 40),
                  Vulkan validation errors (from the capture's .validation.txt)
  fields (fld-*)  score.py (sigma 0.06, tau 0.35) on both images: per-enemy |IoU diff|, recognition agreement
Pass rule (plan): stateHash equal, validation errors 0, lit IoU >= 0.99, max per-enemy |IoU diff| <= 0.01 and
recognition identical for every enemy; since CC-20261129-1 also <= 0.1 % pixels with a diff > 2 per field capture. Writes results/android/eval3-<TAG>/{scenes.csv,fields.csv,summary.md}.

  tools/bench/android_eval3.py TAG --series DIR [--mac-app PATH] [--expect-scenes N --expect-fields N]
Diagnostic flags of the Android capture (--validate, --sync-validate, --compression X) are dropped for the Mac render.
Field rows also carry the whole-image mean |diff| / 255 and % pixels with a channel diff > 2 of their capture, and
captures.csv has one row per field capture (for the afbc repro: corruption shows there even when scoring fails).
"""
import argparse, csv, pathlib, re, shlex, subprocess, sys
import numpy as np
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/legibility"))
import score  # noqa: E402

APP = ROOT / "build/dd/Build/Products/Release/ParticleParty.app/Contents/MacOS/ParticleParty"
EXPECTED_SCENES = 6    # grid, boss x stateless, compute, cpu (android_series.sh cap)
EXPECTED_FIELDS = 27   # 9 shapes x 32/128/512 dots
CAP_PCT_MAX = 0.1      # % of pixels with a channel diff > 2 per field capture (11-28 x6p: clean <= 0.003, corrupt >= 1.5)


def state_hash(txt):
    if not pathlib.Path(txt).exists():   # a missing sidecar is a hash mismatch, not a crash (CC-20261201-3 F8)
        return None
    m = re.search(r"stateHash ([0-9a-f]{16})", pathlib.Path(txt).read_text(errors="replace"))
    return m.group(1) if m else None


def val_errors(folder):
    """Validation errors as the app reported them in the launch's pulled status.txt ("done ... validation-errors N")."""
    f = folder / "status.txt"
    m = re.search(r"validation-errors (\d+)", f.read_text(errors="replace")) if f.exists() else None
    return int(m.group(1)) if m else None


DIAG_FLAGS = {"--validate": 0, "--sync-validate": 0, "--compression": 1}   # flag -> number of values it takes


def mac_args(args):
    """The Android capture arguments minus the Android-only diagnostic flags (and their values)."""
    out, i = [], 0
    while i < len(args):
        if args[i] in DIAG_FLAGS: i += 1 + DIAG_FLAGS[args[i]]; continue
        out.append(args[i]); i += 1
    return out


def compression(txt):
    """The capture sidecar's compression line ("compression off|default <per-target report>"), or "" if none."""
    m = re.search(r"^compression (.*)$", pathlib.Path(txt).read_text(errors="replace"), re.M) if pathlib.Path(txt).exists() else None
    return m.group(1) if m else ""


def img(p):
    return np.asarray(Image.open(p).convert("RGB"), dtype=np.int16)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("tag")
    ap.add_argument("--mac-app", default=str(APP))
    ap.add_argument("--series", required=True, help="results/android/series-...-cap folder (its run.log holds the arguments)")
    ap.add_argument("--out", help="output folder name under results/android (default eval3-<TAG>); TAG must be the label prefix")
    ap.add_argument("--expect-scenes", type=int, default=EXPECTED_SCENES)
    ap.add_argument("--expect-fields", type=int, default=EXPECTED_FIELDS)
    a = ap.parse_args()
    out = ROOT / "results/android" / (a.out or f"eval3-{a.tag}")
    ref = out / "macref"; ref.mkdir(parents=True, exist_ok=True)
    for stale in ("summary.md", "scenes.csv", "fields.csv", "captures.csv"):   # never leave an older run's verdict behind
        (out / stale).unlink(missing_ok=True)
    is_scene = lambda lb: lb.startswith(f"{a.tag}-cap-")
    is_field = lambda lb: lb.startswith(f"{a.tag}-fld-")

    # arguments per label from the series log ("[hh:mm:ss WIB] capture LABEL: ARGS")
    args_by_label, run_args = {}, {}
    for line in (pathlib.Path(a.series) / "run.log").read_text(errors="replace").splitlines():
        m = re.match(r"\[[^\]]+\] capture (\S+): (.*)$", line)
        if m:
            run_args[m.group(1)] = shlex.split(m.group(2))
            args_by_label[m.group(1)] = mac_args(run_args[m.group(1)])
    launches = list(csv.DictReader(open(pathlib.Path(a.series) / "launches.csv")))

    ideal_csv = out / "ideal_track.csv"
    if not ideal_csv.exists() or ideal_csv.stat().st_size == 0:
        tmp = ideal_csv.with_suffix(".tmp")
        with open(tmp, "w") as f:
            subprocess.run([str(ROOT / "build/ideal_track"), "20000"], check=True, stdout=f)
        tmp.rename(ideal_csv)
    ideal = score.load_ideal(ideal_csv)
    extent = {k: float(abs(v).max()) for k, v in ideal.items()}

    scenes, fields, captures, problems = [], [], [], []
    # completeness: the series must have planned and run every capture (6 scenes + 27 fields)
    n_scene = sum(is_scene(r["label"]) for r in launches); n_field = sum(is_field(r["label"]) for r in launches)
    if n_scene != a.expect_scenes or n_field != a.expect_fields:
        problems.append(f"series has {n_scene} scene / {n_field} field launches, expected {a.expect_scenes} / {a.expect_fields}")
    field_caps = 0
    for row in launches:
        label = row["label"]
        if row["status"] != "ok":
            problems.append(f"{label}: launch {row['status']}"); continue
        fo = ROOT / "results/android" / row["runid"] if row.get("runid") else None
        if fo is None or not fo.is_dir():
            problems.append(f"{label}: result folder {row.get('runid') or '?'} missing"); continue
        apng = fo / f"{label}.png"
        if not apng.exists():
            problems.append(f"{label}: no PNG"); continue
        mpng = ref / f"{label}.png"
        if label not in args_by_label:
            problems.append(f"{label}: no arguments in run.log"); continue
        if not (is_scene(label) or is_field(label)):
            problems.append(f"{label}: neither a scene nor a field label"); continue
        # the diagnostic mode asked for must be the one the app reports (an older APK ignores the flags)
        raw = run_args.get(label, [])
        side = apng.with_suffix(".txt").read_text(errors="replace") if apng.with_suffix(".txt").exists() else ""
        if "--compression" in raw:
            want = raw[raw.index("--compression") + 1] if raw.index("--compression") + 1 < len(raw) else "?"
            m = re.search(rf"^compression {re.escape(want)} (.*)$", side, re.M)
            if not m:
                problems.append(f"{label}: --compression {want} asked, sidecar does not report it"); continue
            # off: every render target must report VK_IMAGE_COMPRESSION_DISABLED_EXT (flags=0x4) (CC-20261201-3 F2)
            flags = re.findall(r"flags=(0x[0-9a-fA-F]+)", m.group(1))
            if want == "off" and (not flags or any(int(f, 16) != 0x4 for f in flags)):
                problems.append(f"{label}: --compression off asked, targets report flags {flags or 'none'}"); continue
        if "--sync-validate" in raw and not re.search(r"^syncValidation 1$", side, re.M):
            problems.append(f"{label}: --sync-validate asked, sidecar does not report it"); continue
        subprocess.run([a.mac_app, "--capture", str(mpng)] + args_by_label[label], check=True, capture_output=True, timeout=120)
        ve = val_errors(fo)
        ha, hm = state_hash(apng.with_suffix(".txt")), state_hash(mpng.with_suffix(".txt"))
        if is_scene(label):
            x, y = img(apng), img(mpng)
            if x.shape != y.shape:
                problems.append(f"{label}: size {x.shape} vs {y.shape}"); continue
            d = np.abs(x - y)
            la, lm = x.max(axis=2) > 40, y.max(axis=2) > 40
            union = (la | lm).sum()
            scenes.append({"label": label, "hash_android": ha, "hash_mac": hm, "hash_equal": int(ha == hm and ha is not None),
                           "mean_absdiff": float(d.mean()), "pct_px_gt2": float((d.max(axis=2) > 2).mean() * 100),
                           "lit_iou": float((la & lm).sum() / union) if union else 0.0, "validation_errors": ve})   # two blank images fail (F8)
        else:
            x, y = img(apng), img(mpng)
            if x.shape != y.shape:
                problems.append(f"{label}: size {x.shape} vs {y.shape}"); continue
            d = np.abs(x - y)
            cap_mean, cap_pct = float(d.mean()), float((d.max(axis=2) > 2).mean() * 100)
            ra = score.score_capture(str(apng), ideal, 0.06, 0.35, extent)
            rm = score.score_capture(str(mpng), ideal, 0.06, 0.35, extent)
            # per-capture checks, independent of the enemy rows
            if ha is None or ha != hm: problems.append(f"{label}: stateHash differs ({ha} vs {hm})")
            if ve != 0: problems.append(f"{label}: validation errors {ve}")
            captures.append({"label": label, "runid": row["runid"], "hash_equal": int(ha == hm and ha is not None),
                             "validation_errors": ve, "mean_absdiff": cap_mean, "pct_px_gt2": cap_pct,
                             "compression": compression(apng.with_suffix(".txt"))})
            if not ra or len(ra) != len(rm):
                problems.append(f"{label}: {len(ra)} vs {len(rm)} scored enemies"); continue
            if [(p["entity"], p["shape"], p["dots"]) for p in ra] != [(q["entity"], q["shape"], q["dots"]) for q in rm]:
                problems.append(f"{label}: enemy identity/order differs"); continue
            field_caps += 1
            for p, q in zip(ra, rm):
                fields.append({"label": label, "shape": p["shape"], "dots": p["dots"], "entity": p["entity"],
                               "iou_android": p["iou"], "iou_mac": q["iou"], "iou_absdiff": abs(p["iou"] - q["iou"]),
                               "recognised_android": p["recognised"], "recognised_mac": q["recognised"],
                               "hash_equal": int(ha == hm and ha is not None), "validation_errors": ve,
                               "cap_mean_absdiff": cap_mean, "cap_pct_px_gt2": cap_pct})

    for name, rows in (("scenes.csv", scenes), ("fields.csv", fields), ("captures.csv", captures)):
        if rows:
            with open(out / name, "w", newline="") as f:
                w = csv.DictWriter(f, fieldnames=list(rows[0].keys())); w.writeheader(); w.writerows(rows)

    fail = list(problems)
    for s in scenes:
        if not s["hash_equal"]: fail.append(f"{s['label']}: stateHash differs")
        if s["validation_errors"] != 0: fail.append(f"{s['label']}: validation errors {s['validation_errors']}")
        if not s["lit_iou"] >= 0.99: fail.append(f"{s['label']}: lit IoU {s['lit_iou']:.4f}")
    if len(scenes) != a.expect_scenes: fail.append(f"{len(scenes)} scenes compared, expected {a.expect_scenes}")
    if field_caps != a.expect_fields: fail.append(f"{field_caps} field captures compared, expected {a.expect_fields}")
    for c in captures:   # whole image (CC-20261129-1 F5): corruption outside the enemy crops must fail too
        if c["pct_px_gt2"] > CAP_PCT_MAX: fail.append(f"{c['label']}: {c['pct_px_gt2']:.3f} % px with a diff > 2 (max {CAP_PCT_MAX})")
    for r in fields:
        if not r["iou_absdiff"] <= 0.01: fail.append(f"{r['label']} e{r['entity']}: |IoU diff| {r['iou_absdiff']:.4f}")
        if r["recognised_android"] != r["recognised_mac"]: fail.append(f"{r['label']} e{r['entity']}: recognition differs")
    mx = max((r["iou_absdiff"] for r in fields), default=float("nan"))
    lines = [f"# Eval 3 equivalence, {a.tag}", "",
             f"- scenes: {len(scenes)}, fields: {len({r['label'] for r in fields})} captures / {len(fields)} enemies",
             f"- max per-enemy |IoU diff| {mx:.4f}; min scene lit IoU {min((s['lit_iou'] for s in scenes), default=float('nan')):.4f}",
             f"- verdict: {'PASS' if not fail else 'FAIL'} ({len(fail)} problems)"] + [f"  - {x}" for x in fail]
    (out / "summary.md").write_text("\n".join(lines) + "\n")
    print("\n".join(lines))
    return 0 if not fail else 1


if __name__ == "__main__":
    sys.exit(main())
