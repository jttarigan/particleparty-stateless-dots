# ParticleParty: stateless glowing-dot characters on mobile GPUs (code and data)

Code and data for the article **"Stateless Particles on Mobile GPUs: Cost and Legibility"** (J. T. Tarigan, submitted
to PeerJ Computer Science). ParticleParty is a small autofire game whose characters are clouds of glowing dots. Each
character is one 128-byte record; the vertex shader computes every dot as a pure function of the record, the dot index
and time (assembly, flow on closed paths, strays, hits, death), so no per-dot state is stored. The repository holds the
game, the stateful baselines it is compared with, the measurement and analysis tools, and every result the article
reports.

Code: MIT licence (`LICENSE`). Data (`results/`, `docs/data/`): CC BY 4.0 (`LICENSE-DATA`). Please cite the article
and this archive (`CITATION.cff`).

## Layout

| Folder | Contents |
|---|---|
| `core/` | Portable C++17 core behind a C interface: fixed-tick simulation, entity records, shapes (primitive lists and vertex loops of the nine shapes), the dot function `pp_dotmath.h` shared by every platform, the CPU-stateful baseline (`core/baselines/`), tests. `make -C core` builds the determinism test (`core/build/pp_tests`) and a headless runner. |
| `apple/`, `ParticleParty.xcodeproj`, `project.yml` | Apple shell (SwiftUI + Metal) for macOS and iOS/iPadOS: renderer, Metal shaders (stateless vertex path, GPU-stateful compute baseline, bloom), bench and capture modes (`Capture.swift`). |
| `android/` | Android shell: C++ native activity with an offscreen Vulkan renderer linking the same core, the same methods and bench modes, GLSL shaders. `android/build.sh` builds the APK and the headless binary. |
| `tools/bench/` | Device sweeps and gates (Mac, iPhone/iPad over devicectl, Android over adb), summaries and cost-model fits, method comparison, power windows, figures 3-5. |
| `tools/legibility/` | Legibility proxy: ideal tracks (`ideal_track.cpp`), capture sweep, scoring (IoU, outline coverage, template recognition), analysis, sensitivity, cost per legible enemy (`pareto.py`), figures 6-7. |
| `tools/peerj/` | Figure 1 (gameplay captures and enemy life strip) and Figure 2 (shape grid). |
| `results/bench/` | One folder per benchmark run (`<UTC stamp>-<device>-<evaluation>-<scene>-<method>`): `summary.csv` (per-configuration statistics), per-frame timings, `env.txt` (device, OS, power and thermal state, build), logs. Paced on-screen runs end in `-paced` (frame logs). |
| `results/android/` | Android sessions and series: per-launch folders with timings, `launches.csv`, `env_before.txt`, Perfetto GPU-frequency traces, equivalence captures. |
| `results/legibility/` | Legibility sweeps: captures (PNG), per-character scores, ideal tracks. |
| `results/fig1/`, `results/fig2/` | Inputs of Figures 1 and 2. |
| `docs/data/` | Derived tables: cost models per device and evaluation, method comparisons, Android checks and cost models, legibility, sensitivity and Pareto tables. |

Device short names in folder names: `m5` MacBook Air M5, `ip12` iPhone 12 (A14), `ippro3` iPad Pro 12.9-inch 3rd gen.
(A12X), `ipmini6` iPad mini 6th gen. (A15), `ks` iPhone 17 Pro Max (A19 Pro), `x6p` POCO X6 Pro (Mali-G615), `a56`
Galaxy A56 (Xclipse 540), `fold8` Galaxy Z Fold 8 (Adreno 840). Device names, UDIDs, serial numbers, local paths and
network addresses were removed from the logs (`<device-name>`, `<udid-...>`, `<serial>`, `<lan-ip>`, `~`).

## From the article to the files

| Article item | Data | Produced by |
|---|---|---|
| Fig. 1 | `results/fig1/20261206T070204Z/` | `tools/peerj/fig1.py` (Mac offscreen captures, `--game --evade 3:0.3`) |
| Fig. 2 | `results/fig2/20261206T071946Z/track_strays.csv` | `tools/peerj/fig_shapes_grid.py <csv> 8` |
| Fig. 3, Table S2 (evaluation 1 cost models) | `results/bench/*-e1-*`, `docs/data/eval1_*_costmodels.md` | `tools/bench/summarize.py`, `tools/bench/figures.py --e1` |
| Fig. 4, Table 1 (evaluation 2, Apple devices) | `results/bench/*-e2-*`, `docs/data/eval2_*.md`, `docs/data/eval2_*_costmodels.md` | `tools/bench/compare_methods.py`, `tools/bench/figures.py --e2` |
| Section 4.2 caveat (M5 power and clock windows) | `results/bench/*-m5-spin-*`, `*-m5-diag-*`, `docs/data/eval2_m5_power.md`, `docs/data/m5_spin_power.md` | `tools/bench/power_windows.py`, `tools/bench/mac_spin_control.sh` |
| Paced 60 Hz runs (Section 4.2) | `results/bench/*-paced/` | Apple game mode frame logs |
| Fig. 5, Section 4.3, Table S3 (Android) | `results/android/`, `docs/data/android/` | `tools/bench/android_analysis.py`, `tools/bench/figure_android.py`, `android_gpufreq.py`, `android_nck.py`, `android_cpuck.py` |
| Table 2 (local slopes), Table S4 (cost per legible enemy) | `docs/data/eval4_pareto.md`, `docs/data/eval4_pareto.csv` | `tools/legibility/pareto.py` |
| Figs. 6-7, Sections 4.4-4.6 (legibility) | `results/legibility/`, `docs/data/eval4_legibility.md`, `docs/data/eval4_sensitivity.md` | `tools/legibility/sweep.py`, `score.py`, `analyse.py`, `sensitivity.py`, `figures.py` |
| Table S1 (parameters) | `core/` (`PPConfig` defaults), `apple/ParticleParty/Sources/Knobs.swift` | |

## Building

- Core and tests: `make -C core && core/build/pp_tests` (clang or gcc, C++17).
- Apple: Xcode 27 (`xcodebuild -project ParticleParty.xcodeproj -scheme ParticlePartyMac -configuration Release build`;
  iOS scheme `ParticleParty`). `project.yml` regenerates the project with XcodeGen. Set your own signing team.
- Android: NDK r27c, build-tools 34, JDK 17; see `android/build.sh`. The bench runs offscreen, without a window.
- Ideal tracks for the legibility proxy: `clang++ -std=c++17 -O2 -ffp-contract=off -Icore/include core/src/*.cpp tools/legibility/ideal_track.cpp -o build/ideal_track`.

Device scripts in `tools/bench/` were written for the author's machines (Wi-Fi debugging, a fixed device list and
local power gates); read them as a record of the protocol and adapt the device handling before reuse.
