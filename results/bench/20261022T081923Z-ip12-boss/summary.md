# Bench summary (4 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 2 | 6.028 | 6.175 | 0.034 | 0.613 | 0.005 | 7.484 | 301.4 |
| 80001 | 2 | 14.320 | 16.422 | 0.843 | 0.630 | 0.006 | 15.465 | 179.0 |

fit: gpu p50 = 3.264 ms + 138.20 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 97001, for 8 ms (half budget): 34267

## Cost model per configuration

| device | gpu | phase | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | flow | 0.034 | 1 | 1 | 3.264 | 138.20 | 1.000 | 34267 |
