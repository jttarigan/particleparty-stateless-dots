# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.692 | 1.938 | 0.027 | 0.037 | 0.001 | 3.819 | 34.6 |
| 40001 | 3 | 0.811 | 2.665 | 0.005 | 0.036 | 0.001 | 3.912 | 20.3 |
| 80001 | 3 | 1.134 | 1.512 | 0.022 | 0.036 | 0.001 | 4.069 | 14.2 |
| 102401 | 3 | 1.276 | 1.653 | 0.004 | 0.036 | 0.001 | 4.167 | 12.5 |

fit: gpu p50 = 0.537 ms + 7.29 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 2214048, for 8 ms (half budget): 1024220
cpu fit: cpu p50 = 0.036 ms + -0.00 ns/dot x dots (R^2 0.233)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.537 | 7.29 | 0.997 | 1024220 | 0.036 | -0.00 |
