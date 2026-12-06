# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.387 | 0.401 | 0.001 | 0.892 | 0.001 | 1.490 | 19.3 |
| 40001 | 3 | 0.795 | 0.928 | 0.004 | 1.785 | 0.001 | 2.935 | 19.9 |
| 80001 | 3 | 1.120 | 3.696 | 0.005 | 3.531 | 0.001 | 5.312 | 14.0 |
| 102401 | 3 | 1.291 | 4.369 | 0.001 | 4.510 | 0.002 | 6.720 | 12.6 |

fit: gpu p50 = 0.268 ms + 10.40 ns/dot x dots (R^2 0.953); dots for a 16.7 ms frame alone: 1577762, for 8 ms (half budget): 743747
cpu fit: cpu p50 = 0.022 ms + 43.86 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 0.268 | 10.40 | 0.953 | 743747 | 0.022 | 43.86 |
