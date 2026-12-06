# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / compute / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 4.439 | 4.963 | 0.052 | 0.623 | 0.006 | 6.209 | 221.9 |
| 80001 | 3 | 9.495 | 9.614 | 0.070 | 0.630 | 0.006 | 11.178 | 118.7 |

fit: gpu p50 = 2.754 ms + 84.26 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 165150, for 8 ms (half budget): 62260
cpu fit: cpu p50 = 0.621 ms + 0.12 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | compute | 0 | flow | mandala | 0.034 | 1 | 1 | 2.754 | 84.26 | 1.000 | 62260 | 0.621 | 0.12 |
