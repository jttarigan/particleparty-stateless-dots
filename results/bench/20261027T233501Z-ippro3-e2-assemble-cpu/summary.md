# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x8 threads / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 3.794 | 4.768 | 0.042 | 1.476 | 0.004 | 6.290 | 189.7 |
| 80001 | 3 | 6.467 | 7.010 | 0.017 | 2.989 | 0.005 | 11.867 | 80.8 |

fit: gpu p50 = 2.903 ms + 44.55 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 309009, for 8 ms (half budget): 114403
cpu fit: cpu p50 = 0.971 ms + 25.23 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | cpu | 8 | assemble | ring | 0.034 | 1 | 1 | 2.903 | 44.55 | 1.000 | 114403 | 0.971 | 25.23 |
