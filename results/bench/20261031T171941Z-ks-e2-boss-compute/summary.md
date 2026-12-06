# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / compute / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.692 | 2.503 | 0.294 | 0.385 | 0.003 | 1.917 | 34.6 |
| 80001 | 3 | 1.286 | 1.645 | 0.020 | 0.386 | 0.003 | 2.007 | 16.1 |

fit: gpu p50 = 0.493 ms + 9.91 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1632623, for 8 ms (half budget): 757602
cpu fit: cpu p50 = 0.385 ms + 0.02 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | flow | mandala | 0.034 | 1 | 1 | 0.493 | 9.91 | 1.000 | 757602 | 0.385 | 0.02 |
