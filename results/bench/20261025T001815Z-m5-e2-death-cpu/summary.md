# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 0.547 | 0.753 | 0.002 | 0.361 | 0.003 | 1.121 | 25.6 |
| 81387 | 3 | 1.276 | 1.461 | 0.001 | 0.868 | 0.003 | 2.396 | 15.7 |

fit: gpu p50 = 0.286 ms + 12.16 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1346779, for 8 ms (half budget): 634079
cpu fit: cpu p50 = 0.181 ms + 8.44 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | death | ring | 0.034 | 1 | 1 | 0.286 | 12.16 | 1.000 | 634079 | 0.181 | 8.44 |
