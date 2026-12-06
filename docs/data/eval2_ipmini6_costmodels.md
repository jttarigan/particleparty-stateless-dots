# Bench summary (222 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 3.012 | 6.030 | 0.015 | 0.560 | 0.005 | 4.479 | 150.6 |
| 80001 | 3 | 6.569 | 6.912 | 0.026 | 0.576 | 0.005 | 7.988 | 82.1 |

fit: gpu p50 = 1.826 ms + 59.29 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 250361, for 8 ms (half budget): 104131
cpu fit: cpu p50 = 0.554 ms + 0.27 ns/dot x dots (R^2 1.000)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 3.601 | 6.218 | 0.012 | 0.599 | 0.008 | 5.125 | 168.4 |
| 81387 | 3 | 8.475 | 8.873 | 0.012 | 0.604 | 0.008 | 9.862 | 104.1 |

fit: gpu p50 = 1.864 ms + 81.23 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 182276, for 8 ms (half budget): 75540
cpu fit: cpu p50 = 0.597 ms + 0.08 ns/dot x dots (R^2 1.000)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 3.106 | 3.864 | 0.004 | 0.554 | 0.005 | 4.500 | 155.3 |
| 80001 | 3 | 6.813 | 6.848 | 0.011 | 0.564 | 0.005 | 8.179 | 85.2 |

fit: gpu p50 = 1.870 ms + 61.78 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 239544, for 8 ms (half budget): 99219
cpu fit: cpu p50 = 0.551 ms + 0.15 ns/dot x dots (R^2 1.000)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.290 | 1.303 | 0.003 | 0.292 | 0.005 | 2.371 | 644.7 |
| 5001 | 3 | 1.414 | 1.427 | 0.006 | 0.292 | 0.005 | 2.495 | 282.8 |
| 10001 | 3 | 1.563 | 1.577 | 0.007 | 0.293 | 0.005 | 2.642 | 156.2 |
| 20001 | 3 | 2.048 | 2.067 | 0.007 | 0.292 | 0.005 | 3.139 | 102.4 |
| 40001 | 3 | 3.185 | 3.207 | 0.010 | 0.298 | 0.005 | 4.287 | 79.6 |
| 80001 | 3 | 5.499 | 5.522 | 0.016 | 0.296 | 0.005 | 6.599 | 68.7 |
| 102401 | 3 | 6.811 | 6.846 | 0.009 | 0.302 | 0.005 | 7.938 | 66.5 |

fit: gpu p50 = 1.055 ms + 55.60 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 280825, for 8 ms (half budget): 124899
cpu fit: cpu p50 = 0.292 ms + 0.08 ns/dot x dots (R^2 0.745)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.222 | 3.037 | 0.022 | 0.553 | 0.005 | 3.648 | 1110.3 |
| 5001 | 3 | 2.321 | 2.334 | 0.017 | 0.547 | 0.005 | 3.680 | 464.2 |
| 10001 | 3 | 2.487 | 2.503 | 0.014 | 0.556 | 0.005 | 3.839 | 248.7 |
| 20001 | 3 | 3.028 | 3.057 | 0.019 | 0.549 | 0.005 | 4.352 | 151.4 |
| 40001 | 3 | 4.194 | 4.232 | 0.027 | 0.555 | 0.005 | 5.522 | 104.8 |
| 80001 | 3 | 6.536 | 6.579 | 0.024 | 0.565 | 0.005 | 7.892 | 81.7 |
| 102401 | 3 | 7.851 | 7.897 | 0.023 | 0.567 | 0.005 | 9.130 | 76.7 |

fit: gpu p50 = 1.983 ms + 56.88 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 258216, for 8 ms (half budget): 105782
cpu fit: cpu p50 = 0.550 ms + 0.17 ns/dot x dots (R^2 0.818)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.230 | 1.240 | 0.003 | 1.244 | 0.005 | 3.197 | 614.8 |
| 5001 | 3 | 1.341 | 1.349 | 0.007 | 2.001 | 0.004 | 4.039 | 268.2 |
| 10001 | 3 | 1.473 | 1.480 | 0.006 | 1.965 | 0.002 | 4.333 | 147.2 |
| 20001 | 3 | 1.871 | 1.885 | 0.005 | 2.586 | 0.003 | 5.237 | 93.6 |
| 40001 | 3 | 2.894 | 2.905 | 0.003 | 4.209 | 0.003 | 7.598 | 72.4 |
| 80001 | 3 | 5.086 | 5.114 | 0.003 | 6.665 | 0.003 | 12.351 | 63.6 |
| 102401 | 3 | 6.290 | 6.354 | 0.010 | 8.057 | 0.003 | 14.920 | 61.4 |

fit: gpu p50 = 0.992 ms + 51.06 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 307070, for 8 ms (half budget): 137263
cpu fit: cpu p50 = 1.374 ms + 65.94 ns/dot x dots (R^2 0.995)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.169 | 3.006 | 0.001 | 1.494 | 0.005 | 4.272 | 1084.0 |
| 5001 | 3 | 2.255 | 2.266 | 0.007 | 2.199 | 0.004 | 5.388 | 450.9 |
| 10001 | 3 | 2.398 | 2.413 | 0.002 | 2.710 | 0.003 | 5.938 | 239.8 |
| 20001 | 3 | 2.899 | 2.919 | 0.008 | 3.917 | 0.003 | 7.404 | 144.9 |
| 40001 | 3 | 3.995 | 4.026 | 0.018 | 6.792 | 0.003 | 11.384 | 99.9 |
| 80001 | 3 | 6.039 | 6.140 | 0.010 | 6.368 | 0.003 | 13.008 | 75.5 |
| 102401 | 3 | 7.389 | 7.425 | 0.033 | 8.155 | 0.003 | 16.243 | 72.2 |

fit: gpu p50 = 1.941 ms + 52.25 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 281880, for 8 ms (half budget): 115951
cpu fit: cpu p50 = 2.299 ms + 59.91 ns/dot x dots (R^2 0.844)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 2.878 | 4.232 | 0.009 | 1.864 | 0.003 | 5.415 | 143.9 |
| 80001 | 3 | 6.146 | 6.461 | 0.010 | 2.476 | 0.003 | 9.753 | 76.8 |

fit: gpu p50 = 1.789 ms + 54.45 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 273266, for 8 ms (half budget): 114052
cpu fit: cpu p50 = 1.661 ms + 10.19 ns/dot x dots (R^2 1.000)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 3.441 | 5.133 | 0.013 | 1.965 | 0.005 | 6.109 | 160.9 |
| 81387 | 3 | 8.018 | 8.414 | 0.026 | 2.943 | 0.006 | 12.587 | 98.5 |

fit: gpu p50 = 1.810 ms + 76.28 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 194813, for 8 ms (half budget): 81153
cpu fit: cpu p50 = 1.616 ms + 16.30 ns/dot x dots (R^2 1.000)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 2.918 | 4.049 | 0.009 | 1.856 | 0.002 | 5.435 | 145.9 |
| 80001 | 3 | 6.191 | 6.221 | 0.005 | 2.850 | 0.003 | 10.539 | 77.4 |

fit: gpu p50 = 1.827 ms + 54.56 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 272078, for 8 ms (half budget): 113156
cpu fit: cpu p50 = 1.525 ms + 16.56 ns/dot x dots (R^2 1.000)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.235 | 1.243 | 0.007 | 0.709 | 0.005 | 2.669 | 617.0 |
| 5001 | 3 | 1.338 | 1.347 | 0.028 | 1.153 | 0.005 | 3.233 | 267.6 |
| 10001 | 3 | 1.464 | 1.474 | 0.013 | 1.874 | 0.005 | 3.885 | 146.4 |
| 20001 | 3 | 1.875 | 1.887 | 0.009 | 1.720 | 0.003 | 4.274 | 93.7 |
| 40001 | 3 | 2.949 | 2.962 | 0.005 | 1.721 | 0.003 | 5.545 | 73.7 |
| 80001 | 3 | 5.118 | 5.136 | 0.006 | 2.196 | 0.003 | 8.561 | 64.0 |
| 102401 | 3 | 6.344 | 6.362 | 0.008 | 2.672 | 0.003 | 10.460 | 62.0 |

fit: gpu p50 = 0.991 ms + 51.61 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 303827, for 8 ms (half budget): 135822
cpu fit: cpu p50 = 1.200 ms + 14.05 ns/dot x dots (R^2 0.743)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.176 | 2.998 | 0.010 | 0.964 | 0.005 | 3.917 | 1087.4 |
| 5001 | 3 | 2.254 | 2.265 | 0.016 | 1.413 | 0.005 | 4.424 | 450.6 |
| 10001 | 3 | 2.399 | 2.413 | 0.015 | 2.129 | 0.005 | 5.106 | 239.9 |
| 20001 | 3 | 2.913 | 2.934 | 0.010 | 1.853 | 0.003 | 5.495 | 145.7 |
| 40001 | 3 | 3.997 | 4.030 | 0.015 | 1.823 | 0.003 | 6.732 | 99.9 |
| 80001 | 3 | 6.178 | 6.204 | 0.002 | 2.401 | 0.003 | 9.650 | 77.2 |
| 102401 | 3 | 7.406 | 7.440 | 0.011 | 2.738 | 0.003 | 11.704 | 72.3 |

fit: gpu p50 = 1.941 ms + 52.96 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 278139, for 8 ms (half budget): 114417
cpu fit: cpu p50 = 1.434 ms + 12.66 ns/dot x dots (R^2 0.709)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 3.334 | 4.202 | 0.018 | 0.496 | 0.005 | 4.630 | 166.7 |
| 80001 | 3 | 7.975 | 8.300 | 0.310 | 0.503 | 0.005 | 9.030 | 99.7 |

fit: gpu p50 = 1.788 ms + 77.34 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 192420, for 8 ms (half budget): 80322
cpu fit: cpu p50 = 0.493 ms + 0.12 ns/dot x dots (R^2 1.000)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 4.598 | 5.976 | 0.029 | 0.506 | 0.008 | 5.912 | 215.0 |
| 81387 | 3 | 8.412 | 11.330 | 0.600 | 0.506 | 0.008 | 9.779 | 103.4 |

fit: gpu p50 = 3.238 ms + 63.57 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 211284, for 8 ms (half budget): 74906
cpu fit: cpu p50 = 0.506 ms + -0.00 ns/dot x dots (R^2 1.000)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 4.700 | 6.080 | 0.006 | 0.496 | 0.005 | 5.987 | 235.0 |
| 80001 | 3 | 8.073 | 9.783 | 0.259 | 0.496 | 0.005 | 9.478 | 100.9 |

fit: gpu p50 = 3.575 ms + 56.22 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 232895, for 8 ms (half budget): 78693
cpu fit: cpu p50 = 0.495 ms + 0.01 ns/dot x dots (R^2 1.000)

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
| iPad14,1 | Apple A15 GPU | compute | 0 | assemble | ring | 0.034 | 1 | 1 | 1.826 | 59.29 | 1.000 | 104131 | 0.554 | 0.27 |
| iPad14,1 | Apple A15 GPU | compute | 0 | death | ring | 0.034 | 1 | 1 | 1.864 | 81.23 | 1.000 | 75540 | 0.597 | 0.08 |
| iPad14,1 | Apple A15 GPU | compute | 0 | flow | mandala | 0.034 | 1 | 1 | 1.870 | 61.78 | 1.000 | 99219 | 0.551 | 0.15 |
| iPad14,1 | Apple A15 GPU | compute | 0 | flow | ring | 0.034 | 1 | 0 | 1.055 | 55.60 | 0.998 | 124899 | 0.292 | 0.08 |
| iPad14,1 | Apple A15 GPU | compute | 0 | flow | ring | 0.034 | 1 | 1 | 1.983 | 56.88 | 0.999 | 105782 | 0.550 | 0.17 |
| iPad14,1 | Apple A15 GPU | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 0.992 | 51.06 | 0.997 | 137263 | 1.374 | 65.94 |
| iPad14,1 | Apple A15 GPU | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 1.941 | 52.25 | 0.998 | 115951 | 2.299 | 59.91 |
| iPad14,1 | Apple A15 GPU | cpu | 6 | assemble | ring | 0.034 | 1 | 1 | 1.789 | 54.45 | 1.000 | 114052 | 1.661 | 10.19 |
| iPad14,1 | Apple A15 GPU | cpu | 6 | death | ring | 0.034 | 1 | 1 | 1.810 | 76.28 | 1.000 | 81153 | 1.616 | 16.30 |
| iPad14,1 | Apple A15 GPU | cpu | 6 | flow | mandala | 0.034 | 1 | 1 | 1.827 | 54.56 | 1.000 | 113156 | 1.525 | 16.56 |
| iPad14,1 | Apple A15 GPU | cpu | 6 | flow | ring | 0.034 | 1 | 0 | 0.991 | 51.61 | 0.997 | 135822 | 1.200 | 14.05 |
| iPad14,1 | Apple A15 GPU | cpu | 6 | flow | ring | 0.034 | 1 | 1 | 1.941 | 52.96 | 0.999 | 114417 | 1.434 | 12.66 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | assemble | ring | 0.034 | 1 | 1 | 1.788 | 77.34 | 1.000 | 80322 | 0.493 | 0.12 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | death | ring | 0.034 | 1 | 1 | 3.238 | 63.57 | 1.000 | 74906 | 0.506 | -0.00 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | mandala | 0.034 | 1 | 1 | 3.575 | 56.22 | 1.000 | 78693 | 0.495 | 0.01 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.099 | 65.32 | 0.998 | 105650 | 0.234 | 0.06 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 2.053 | 65.86 | 0.998 | 90299 | 0.489 | 0.04 |
