#!/usr/bin/env python3
"""Fig. 1 (final, layout of 2026-12-06): a-c = three crowded moments of play 50-58 s into a game (the player autofires
and is steered by the scripted evading input `--evade`, so the game reaches its denser later waves; enemies break up and
their debris is absorbed), d = the swarm scene (all enemy kinds, both tiers), all four full-frame portraits; e = one
triangle enemy's life in seven tiles. Offscreen Mac captures at the game's
native size (1170 x 2532, the paper's benchmark resolution). Replaces the 11-18 hand-made preview.

  python3 tools/figures/fig1.py [--app PATH]  -> results/fig1/<UTC>/ (captures + sidecars) and docs/figures/fig1.png

Untimed captures (no benchmark): the renderer is a pure function of seed, records and time, so the frames are
reproducible. Panel b uses `--field 2`: the field puts its two enemies above and below the player, so the top enemy
is framed without the player's glow (with `--field 1` the enemy sat on the player). The scripted hit (tick 200 =
3.33 s) and kill (tick 240 = 4.0 s) apply to both enemies; only the top one is shown. Times are from spawn (tick 0).
Output 3000 px wide (the journal: 900-3000 px in width and height); labels Helvetica ~2 mm at print size.
"""
import argparse
import datetime
import json
import pathlib
import subprocess

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parents[2]
APP = ROOT / "build/dd/Build/Products/Debug/ParticleParty.app/Contents/MacOS/ParticleParty"
FRAMES = [(18, "0.3 s"), (60, "1.0 s"), (180, "3.0 s, formed"), (204, "3.4 s, hit"), (252, "4.2 s, death"),
          (276, "4.6 s, burst"), (330, "5.5 s, fade")]
SWARM_TICK = 600
GAME = [(11, 3480, "58.0 s"), (3, 3000, "50.0 s"), (9, 3000, "50.0 s")]   # (seed, tick, time) of the gameplay panels
EVADE = "3:0.3"   # scripted evading player (Capture.swift --evade), so the game reaches its denser later waves
HALF = 540                       # crop half-size (px at native size) around the top enemy
OUTW, PAD, GAP, TGAP, LAB, TOPL = 3000, 40, 36, 24, 64, 90   # final pixels


def cap(app, out, *args):
    r = subprocess.run([str(app), "--capture", str(out), *map(str, args)], capture_output=True, text=True, timeout=120)
    if r.returncode:
        raise SystemExit(f"capture failed: {out.name}: {r.stderr}")
    return r.stdout


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--app", default=str(APP))
    a = ap.parse_args()
    out = ROOT / "results/fig1" / datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    out.mkdir(parents=True)
    log = [f"app {a.app}"]
    log.append(cap(a.app, out / "a_swarm.png", "--scene", "swarm", "--tick", SWARM_TICK))
    for seed, t, _ in GAME:
        log.append(cap(a.app, out / f"g_{seed}_{t}.png", "--game", "--evade", EVADE, "--seed", seed, "--tick", t))
    for t, _ in FRAMES:
        log.append(cap(a.app, out / f"b_{t:03d}.png", "--field", 2, "--shape", "tri", "--hit", "200:2", "--kill", 240,
                       "--tick", t))
    (out / "captures.log").write_text("\n".join(log) + "\n")

    j = json.loads((out / f"b_{FRAMES[2][0]:03d}.json").read_text())
    top = max(j["entities"], key=lambda e: e["y"])
    cx = round(j["width"] / 2 + top["x"] * j["ppu"]) + 15          # +15: the triangle points right of its origin
    cy = round(j["height"] / 2 - top["y"] * j["ppu"])
    if cy + HALF > j["height"] / 2 - 60:                             # keep the player's glow (at the centre) out
        raise SystemExit("crop reaches the player")

    font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 40, index=0)
    bold = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 60, index=1)
    pw = (OUTW - 2 * PAD - 3 * GAP) // 4                             # portrait width
    ph = round(pw * 2532 / 1170)
    tile = (OUTW - 2 * PAD - 6 * TGAP) // 7
    H = TOPL + ph + TOPL + tile + LAB + PAD
    fig = Image.new("RGB", (OUTW, H), "white")
    d = ImageDraw.Draw(fig)
    portraits = [out / f"g_{seed}_{t}.png" for seed, t, _ in GAME] + [out / "a_swarm.png"]
    for k, (src, letter) in enumerate(zip(portraits, "abcd")):
        x = PAD + k * (pw + GAP)
        fig.paste(Image.open(src).convert("RGB").resize((pw, ph), Image.LANCZOS), (x, TOPL))
        d.text((x, TOPL - 76), letter, font=bold, fill="black")
    y = TOPL + ph + TOPL
    d.text((PAD, y - 76), "e", font=bold, fill="black")
    for k, (t, label) in enumerate(FRAMES):
        im = Image.open(out / f"b_{t:03d}.png").convert("RGB").crop((cx - HALF, cy - HALF, cx + HALF, cy + HALF))
        x = PAD + k * (tile + TGAP)
        fig.paste(im.resize((tile, tile), Image.LANCZOS), (x, y))
        d.text((x + 2, y + tile + 12), label, font=font, fill="black")
    dst = ROOT / "docs/figures/fig1.png"
    fig.save(dst, dpi=(300, 300))
    meta = {"captures": str(out.relative_to(ROOT)), "swarm_tick": SWARM_TICK, "game": GAME, "evade": EVADE, "frames": FRAMES, "crop_center": [cx, cy],
            "crop_half": HALF, "enemy": top, "size": fig.size}
    (out / "fig1.json").write_text(json.dumps(meta, indent=1) + "\n")
    print(json.dumps(meta))


if __name__ == "__main__":
    main()
