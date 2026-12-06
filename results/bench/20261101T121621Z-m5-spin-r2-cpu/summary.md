# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.398 | 0.416 | 0.031 | 0.246 | 0.000 | 0.816 | 19.9 |
| 40001 | 3 | 0.570 | 0.578 | 0.045 | 0.442 | 0.001 | 1.199 | 14.2 |
| 80001 | 3 | 0.925 | 0.941 | 0.080 | 0.735 | 0.001 | 1.848 | 11.6 |
| 102401 | 3 | 1.130 | 1.143 | 0.153 | 0.946 | 0.001 | 2.235 | 11.0 |

fit: gpu p50 = 0.217 ms + 8.89 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1851408, for 8 ms (half budget): 875773
cpu fit: cpu p50 = 0.091 ms + 8.27 ns/dot x dots (R^2 0.997)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | flow | ring | 0.034 | 1 | 1 | 0.217 | 8.89 | 1.000 | 875773 | 0.091 | 8.27 |
