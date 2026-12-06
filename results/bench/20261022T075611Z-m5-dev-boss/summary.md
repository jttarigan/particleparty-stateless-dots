# Bench summary (4 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 2 | 0.439 | 0.466 | 0.000 | 0.067 | 0.001 | 0.716 | 21.9 |
| 80001 | 2 | 1.020 | 1.230 | 0.004 | 0.065 | 0.001 | 1.302 | 12.7 |

fit: gpu p50 = 0.245 ms + 9.68 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1696180, for 8 ms (half budget): 800827

## Cost model per configuration

| device | gpu | phase | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | flow | 0.034 | 1 | 1 | 0.245 | 9.68 | 1.000 | 800827 |
