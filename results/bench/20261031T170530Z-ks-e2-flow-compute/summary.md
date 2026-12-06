# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.022 | 1.023 | 0.002 | 0.191 | 0.003 | 1.639 | 510.6 |
| 5001 | 3 | 1.076 | 1.078 | 0.000 | 0.196 | 0.003 | 1.697 | 215.2 |
| 10001 | 3 | 1.184 | 1.190 | 0.001 | 0.190 | 0.003 | 1.804 | 118.4 |
| 20001 | 3 | 1.604 | 1.614 | 0.024 | 0.194 | 0.003 | 2.217 | 80.2 |
| 40001 | 3 | 1.340 | 1.355 | 0.005 | 0.191 | 0.003 | 1.872 | 33.5 |
| 80001 | 3 | 1.104 | 1.113 | 0.023 | 0.189 | 0.003 | 1.525 | 13.8 |
| 102401 | 3 | 1.351 | 1.383 | 0.017 | 0.187 | 0.003 | 1.758 | 13.2 |

fit: gpu p50 = 1.201 ms + 1.05 ns/dot x dots (R^2 0.042); dots for a 16.7 ms frame alone: 14699936, for 8 ms (half budget): 6460907
cpu fit: cpu p50 = 0.193 ms + -0.06 ns/dot x dots (R^2 0.607)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.451 | 1.790 | 0.004 | 0.379 | 0.003 | 1.563 | 225.4 |
| 5001 | 3 | 1.843 | 1.849 | 0.002 | 0.387 | 0.003 | 2.642 | 368.6 |
| 10001 | 3 | 1.990 | 2.004 | 0.003 | 0.389 | 0.003 | 2.782 | 199.0 |
| 20001 | 3 | 1.925 | 2.485 | 0.173 | 0.388 | 0.003 | 2.778 | 96.2 |
| 40001 | 3 | 1.627 | 1.823 | 0.090 | 0.384 | 0.003 | 2.287 | 40.7 |
| 80001 | 3 | 1.387 | 1.573 | 0.034 | 0.385 | 0.003 | 2.044 | 17.3 |
| 102401 | 3 | 1.516 | 1.593 | 0.065 | 0.383 | 0.003 | 2.147 | 14.8 |

fit: gpu p50 = 1.527 ms + 0.19 ns/dot x dots (R^2 0.000); dots for a 16.7 ms frame alone: 79595214, for 8 ms (half budget): 34023394
cpu fit: cpu p50 = 0.385 ms + -0.02 ns/dot x dots (R^2 0.040)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | flow | ring | 0.034 | 1 | 0 | 1.201 | 1.05 | 0.042 | 6460907 | 0.193 | -0.06 |
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | flow | ring | 0.034 | 1 | 1 | 1.527 | 0.19 | 0.000 | 34023394 | 0.385 | -0.02 |
