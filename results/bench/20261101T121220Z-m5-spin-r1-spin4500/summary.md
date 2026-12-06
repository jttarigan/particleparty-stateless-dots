# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 1.568 | 2.681 | 0.118 | 0.037 | 0.001 | 6.289 | 78.4 |
| 40001 | 3 | 0.879 | 3.756 | 0.028 | 0.036 | 0.001 | 6.463 | 22.0 |
| 80001 | 3 | 1.155 | 4.623 | 0.004 | 0.036 | 0.001 | 6.701 | 14.4 |
| 102401 | 3 | 1.288 | 4.840 | 0.005 | 0.036 | 0.001 | 6.774 | 12.6 |

fit: gpu p50 = 1.303 ms + -1.32 ns/dot x dots (R^2 0.030); dots for a 16.7 ms frame alone: n/a, for 8 ms (half budget): n/a
cpu fit: cpu p50 = 0.037 ms + -0.01 ns/dot x dots (R^2 0.938)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 1.303 | -1.32 | 0.030 | n/a | 0.037 | -0.01 |
