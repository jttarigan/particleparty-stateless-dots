# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / compute / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 0.567 | 0.685 | 0.002 | 0.070 | 0.002 | 0.845 | 26.5 |
| 81387 | 3 | 1.331 | 1.453 | 0.005 | 0.074 | 0.002 | 1.603 | 16.4 |

fit: gpu p50 = 0.295 ms + 12.73 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1286020, for 8 ms (half budget): 605130
cpu fit: cpu p50 = 0.069 ms + 0.06 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | compute | 0 | death | ring | 0.034 | 1 | 1 | 0.295 | 12.73 | 1.000 | 605130 | 0.069 | 0.06 |
