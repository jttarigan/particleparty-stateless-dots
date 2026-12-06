# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.432 | 0.478 | 0.016 | 0.049 | 0.001 | 0.671 | 21.6 |
| 40001 | 3 | 0.599 | 0.660 | 0.025 | 0.052 | 0.001 | 0.862 | 15.0 |
| 80001 | 3 | 0.928 | 1.018 | 0.008 | 0.089 | 0.001 | 1.265 | 11.6 |
| 102401 | 3 | 1.088 | 1.181 | 0.024 | 0.056 | 0.001 | 1.377 | 10.6 |

fit: gpu p50 = 0.276 ms + 8.01 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2047503, for 8 ms (half budget): 964649
cpu fit: cpu p50 = 0.047 ms + 0.24 ns/dot x dots (R^2 0.232)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.276 | 8.01 | 0.999 | 964649 | 0.047 | 0.24 |
