# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 1.474 | 1.737 | 0.003 | 0.049 | 0.001 | 2.775 | 73.7 |
| 40001 | 3 | 1.567 | 2.075 | 0.605 | 0.052 | 0.001 | 2.756 | 39.2 |
| 80001 | 3 | 1.696 | 2.144 | 0.299 | 0.064 | 0.001 | 2.973 | 21.2 |
| 102401 | 3 | 1.857 | 2.083 | 0.875 | 0.056 | 0.001 | 3.097 | 18.1 |

fit: gpu p50 = 1.382 ms + 4.39 ns/dot x dots (R^2 0.975); dots for a 16.7 ms frame alone: 3483850, for 8 ms (half budget): 1508057
cpu fit: cpu p50 = 0.047 ms + 0.13 ns/dot x dots (R^2 0.559)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 1.382 | 4.39 | 0.975 | 1508057 | 0.047 | 0.13 |
