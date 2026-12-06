# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 3.106 | 3.864 | 0.004 | 0.554 | 0.005 | 4.500 | 155.3 |
| 80001 | 3 | 6.813 | 6.848 | 0.011 | 0.564 | 0.005 | 8.179 | 85.2 |

fit: gpu p50 = 1.870 ms + 61.78 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 239544, for 8 ms (half budget): 99219
cpu fit: cpu p50 = 0.551 ms + 0.15 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | compute | 0 | flow | mandala | 0.034 | 1 | 1 | 1.870 | 61.78 | 1.000 | 99219 | 0.551 | 0.15 |
