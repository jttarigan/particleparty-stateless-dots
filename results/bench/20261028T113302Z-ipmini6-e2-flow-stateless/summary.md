# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.341 | 1.350 | 0.008 | 0.233 | 0.005 | 2.308 | 670.0 |
| 5001 | 3 | 1.466 | 1.478 | 0.008 | 0.234 | 0.005 | 2.428 | 293.2 |
| 10001 | 3 | 1.686 | 1.697 | 0.007 | 0.233 | 0.005 | 2.640 | 168.6 |
| 20001 | 3 | 2.272 | 2.282 | 0.004 | 0.234 | 0.005 | 3.241 | 113.6 |
| 40001 | 3 | 3.681 | 3.716 | 0.017 | 0.240 | 0.005 | 4.655 | 92.0 |
| 80001 | 3 | 6.496 | 6.531 | 0.005 | 0.237 | 0.005 | 7.469 | 81.2 |
| 102401 | 3 | 7.694 | 8.049 | 0.412 | 0.239 | 0.005 | 8.500 | 75.1 |

fit: gpu p50 = 1.099 ms + 65.32 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 238382, for 8 ms (half budget): 105650
cpu fit: cpu p50 = 0.234 ms + 0.06 ns/dot x dots (R^2 0.549)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.241 | 2.959 | 0.002 | 0.491 | 0.005 | 3.540 | 1120.1 |
| 5001 | 3 | 2.382 | 2.396 | 0.005 | 0.486 | 0.005 | 3.604 | 476.2 |
| 10001 | 3 | 2.639 | 2.662 | 0.002 | 0.491 | 0.005 | 3.854 | 263.9 |
| 20001 | 3 | 3.294 | 3.321 | 0.003 | 0.490 | 0.005 | 4.488 | 164.7 |
| 40001 | 3 | 4.735 | 4.766 | 0.007 | 0.490 | 0.005 | 5.917 | 118.4 |
| 80001 | 3 | 7.521 | 7.578 | 0.004 | 0.494 | 0.005 | 8.669 | 94.0 |
| 102401 | 3 | 8.644 | 9.092 | 0.056 | 0.493 | 0.005 | 9.524 | 84.4 |

fit: gpu p50 = 2.053 ms + 65.86 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 221948, for 8 ms (half budget): 90299
cpu fit: cpu p50 = 0.489 ms + 0.04 ns/dot x dots (R^2 0.457)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.099 | 65.32 | 0.998 | 105650 | 0.234 | 0.06 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 2.053 | 65.86 | 0.998 | 90299 | 0.489 | 0.04 |
