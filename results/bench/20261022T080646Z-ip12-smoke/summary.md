# Bench summary (2 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 1 | 3.095 | 3.122 | 0.000 | 0.572 | 0.005 | 4.421 | 1546.7 |
| 80001 | 1 | 9.785 | 9.884 | 0.000 | 0.610 | 0.006 | 11.349 | 122.3 |

fit: gpu p50 = 2.923 ms + 85.77 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 160276, for 8 ms (half budget): 59190

## Cost model per configuration

| device | gpu | phase | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | flow | 0.034 | 1 | 1 | 2.923 | 85.77 | 1.000 | 59190 |
