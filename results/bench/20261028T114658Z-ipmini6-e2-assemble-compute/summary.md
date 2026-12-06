# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 3.012 | 6.030 | 0.015 | 0.560 | 0.005 | 4.479 | 150.6 |
| 80001 | 3 | 6.569 | 6.912 | 0.026 | 0.576 | 0.005 | 7.988 | 82.1 |

fit: gpu p50 = 1.826 ms + 59.29 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 250361, for 8 ms (half budget): 104131
cpu fit: cpu p50 = 0.554 ms + 0.27 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | compute | 0 | assemble | ring | 0.034 | 1 | 1 | 1.826 | 59.29 | 1.000 | 104131 | 0.554 | 0.27 |
