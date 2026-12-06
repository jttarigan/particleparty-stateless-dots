# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.406 | 0.717 | 0.001 | 0.036 | 0.001 | 1.690 | 20.3 |
| 40001 | 3 | 0.578 | 0.864 | 0.004 | 0.036 | 0.001 | 1.847 | 14.4 |
| 80001 | 3 | 0.906 | 1.185 | 0.003 | 0.037 | 0.001 | 2.172 | 11.3 |
| 102401 | 3 | 1.063 | 1.358 | 0.003 | 0.036 | 0.001 | 2.324 | 10.4 |

fit: gpu p50 = 0.253 ms + 8.01 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2049070, for 8 ms (half budget): 966962
cpu fit: cpu p50 = 0.037 ms + -0.00 ns/dot x dots (R^2 0.060)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.253 | 8.01 | 0.999 | 966962 | 0.037 | -0.00 |
