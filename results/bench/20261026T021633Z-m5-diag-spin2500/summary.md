# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 1.474 | 1.879 | 0.820 | 0.081 | 0.002 | 4.304 | 73.7 |
| 40001 | 3 | 1.995 | 2.353 | 1.067 | 0.052 | 0.001 | 4.725 | 49.9 |
| 80001 | 3 | 3.094 | 3.396 | 2.062 | 0.056 | 0.002 | 5.225 | 38.7 |
| 102401 | 3 | 3.614 | 3.912 | 2.475 | 0.095 | 0.002 | 6.517 | 35.3 |

fit: gpu p50 = 0.953 ms + 26.25 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 598658, for 8 ms (half budget): 268410
cpu fit: cpu p50 = 0.060 ms + 0.17 ns/dot x dots (R^2 0.099)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.953 | 26.25 | 0.999 | 268410 | 0.060 | 0.17 |
