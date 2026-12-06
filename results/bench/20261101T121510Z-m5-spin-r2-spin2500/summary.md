# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.684 | 1.945 | 0.043 | 0.036 | 0.001 | 3.800 | 34.2 |
| 40001 | 3 | 0.813 | 2.601 | 0.011 | 0.036 | 0.001 | 3.880 | 20.3 |
| 80001 | 3 | 1.118 | 1.471 | 0.054 | 0.036 | 0.001 | 4.010 | 14.0 |
| 102401 | 3 | 1.274 | 1.629 | 0.021 | 0.036 | 0.001 | 4.211 | 12.4 |

fit: gpu p50 = 0.533 ms + 7.24 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2227632, for 8 ms (half budget): 1030760
cpu fit: cpu p50 = 0.036 ms + 0.00 ns/dot x dots (R^2 0.135)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.533 | 7.24 | 0.999 | 1030760 | 0.036 | 0.00 |
