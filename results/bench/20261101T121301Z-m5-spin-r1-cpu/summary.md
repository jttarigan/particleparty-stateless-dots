# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.424 | 0.498 | 0.027 | 0.281 | 0.001 | 0.912 | 21.2 |
| 40001 | 3 | 0.572 | 0.762 | 0.040 | 0.445 | 0.001 | 1.257 | 14.3 |
| 80001 | 3 | 0.919 | 1.214 | 0.087 | 0.670 | 0.001 | 1.895 | 11.5 |
| 102401 | 3 | 1.134 | 1.449 | 0.164 | 0.810 | 0.001 | 2.214 | 11.1 |

fit: gpu p50 = 0.239 ms + 8.63 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 1903018, for 8 ms (half budget): 898884
cpu fit: cpu p50 = 0.172 ms + 6.27 ns/dot x dots (R^2 0.995)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | flow | ring | 0.034 | 1 | 1 | 0.239 | 8.63 | 0.998 | 898884 | 0.172 | 6.27 |
