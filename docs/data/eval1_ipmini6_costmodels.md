# Bench summary (224 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x1001 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 4.862 | 4.929 | 0.038 | 0.545 | 0.051 | 6.157 | 121.5 |

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.000 | 1.012 | 0.006 | 0.232 | 0.005 | 1.967 | 499.5 |
| 5001 | 3 | 1.135 | 1.145 | 0.009 | 0.232 | 0.005 | 2.095 | 226.9 |
| 10001 | 3 | 1.403 | 1.413 | 0.009 | 0.232 | 0.005 | 2.363 | 140.3 |
| 20001 | 3 | 1.990 | 2.002 | 0.020 | 0.236 | 0.005 | 2.953 | 99.5 |
| 40001 | 3 | 3.161 | 3.197 | 0.019 | 0.235 | 0.005 | 4.121 | 79.0 |
| 80001 | 3 | 5.450 | 5.496 | 0.011 | 0.237 | 0.005 | 6.428 | 68.1 |

fit: gpu p50 = 0.853 ms + 57.46 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 275291, for 8 ms (half budget): 124392
cpu fit: cpu p50 = 0.232 ms + 0.06 ns/dot x dots (R^2 0.736)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.403 | 1.603 | 0.072 | 0.488 | 0.005 | 2.585 | 701.1 |
| 5001 | 3 | 1.414 | 1.605 | 0.041 | 0.485 | 0.005 | 2.687 | 282.7 |
| 10001 | 3 | 1.710 | 1.731 | 0.014 | 0.488 | 0.005 | 2.928 | 171.0 |
| 20001 | 3 | 2.256 | 2.345 | 0.071 | 0.498 | 0.005 | 3.547 | 112.8 |
| 40001 | 3 | 3.494 | 3.534 | 0.040 | 0.486 | 0.005 | 4.715 | 87.3 |
| 80001 | 3 | 5.780 | 5.835 | 0.021 | 0.508 | 0.005 | 7.037 | 72.2 |

fit: gpu p50 = 1.172 ms + 57.47 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 269647, for 8 ms (half budget): 118798
cpu fit: cpu p50 = 0.486 ms + 0.24 ns/dot x dots (R^2 0.607)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.335 | 1.346 | 0.007 | 0.233 | 0.005 | 2.291 | 667.2 |
| 5001 | 3 | 1.463 | 1.475 | 0.008 | 0.235 | 0.005 | 2.422 | 292.6 |
| 10001 | 3 | 1.673 | 1.691 | 0.009 | 0.235 | 0.005 | 2.630 | 167.3 |
| 20001 | 3 | 2.141 | 2.154 | 0.011 | 0.253 | 0.005 | 3.122 | 107.1 |
| 40001 | 3 | 3.409 | 3.436 | 0.010 | 0.234 | 0.005 | 4.366 | 85.2 |
| 80001 | 3 | 5.932 | 5.972 | 0.006 | 0.237 | 0.005 | 6.904 | 74.1 |

fit: gpu p50 = 1.102 ms + 59.49 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 261701, for 8 ms (half budget): 115955
cpu fit: cpu p50 = 0.238 ms + 0.01 ns/dot x dots (R^2 0.001)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.256 | 2.267 | 0.004 | 0.486 | 0.005 | 3.477 | 1127.2 |
| 5001 | 3 | 2.378 | 2.393 | 0.006 | 0.487 | 0.005 | 3.594 | 475.6 |
| 10001 | 3 | 2.618 | 2.640 | 0.007 | 0.492 | 0.005 | 3.839 | 261.8 |
| 20001 | 3 | 3.112 | 3.133 | 0.028 | 0.491 | 0.005 | 4.333 | 155.6 |
| 40001 | 3 | 4.426 | 4.465 | 0.021 | 0.488 | 0.005 | 5.599 | 110.6 |
| 80001 | 3 | 6.959 | 7.012 | 0.029 | 0.492 | 0.005 | 8.163 | 87.0 |

fit: gpu p50 = 2.030 ms + 60.96 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 240178, for 8 ms (half budget): 97945
cpu fit: cpu p50 = 0.488 ms + 0.04 ns/dot x dots (R^2 0.241)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.004 | 1.013 | 0.009 | 0.232 | 0.005 | 1.965 | 501.5 |
| 5001 | 3 | 1.137 | 1.148 | 0.017 | 0.232 | 0.005 | 2.095 | 227.3 |
| 10001 | 3 | 1.445 | 1.456 | 0.006 | 0.234 | 0.005 | 2.397 | 144.5 |
| 20001 | 3 | 2.080 | 2.091 | 0.009 | 0.234 | 0.005 | 3.043 | 104.0 |
| 40001 | 3 | 3.338 | 3.380 | 0.015 | 0.234 | 0.005 | 4.304 | 83.5 |
| 80001 | 3 | 5.808 | 5.855 | 0.026 | 0.238 | 0.005 | 6.772 | 72.6 |

fit: gpu p50 = 0.845 ms + 62.06 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 255010, for 8 ms (half budget): 115300
cpu fit: cpu p50 = 0.232 ms + 0.08 ns/dot x dots (R^2 0.871)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.535 | 1.632 | 0.090 | 0.488 | 0.005 | 2.745 | 767.0 |
| 5001 | 3 | 1.414 | 1.620 | 0.033 | 0.486 | 0.005 | 2.678 | 282.7 |
| 10001 | 3 | 1.765 | 1.785 | 0.013 | 0.486 | 0.005 | 2.984 | 176.5 |
| 20001 | 3 | 2.424 | 2.444 | 0.021 | 0.486 | 0.005 | 3.642 | 121.2 |
| 40001 | 3 | 3.672 | 3.719 | 0.027 | 0.491 | 0.005 | 4.891 | 91.8 |
| 80001 | 3 | 6.142 | 6.197 | 0.018 | 0.488 | 0.005 | 7.376 | 76.8 |

fit: gpu p50 = 1.222 ms + 61.29 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 252075, for 8 ms (half budget): 110605
cpu fit: cpu p50 = 0.487 ms + 0.03 ns/dot x dots (R^2 0.226)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.336 | 1.346 | 0.007 | 0.233 | 0.005 | 2.297 | 667.5 |
| 5001 | 3 | 1.465 | 1.476 | 0.010 | 0.234 | 0.005 | 2.418 | 292.9 |
| 10001 | 3 | 1.675 | 1.688 | 0.053 | 0.235 | 0.005 | 2.608 | 167.5 |
| 20001 | 3 | 2.273 | 2.283 | 0.016 | 0.234 | 0.005 | 3.237 | 113.7 |
| 40001 | 3 | 3.701 | 3.728 | 0.009 | 0.234 | 0.005 | 4.649 | 92.5 |
| 80001 | 3 | 6.493 | 6.528 | 0.044 | 0.237 | 0.005 | 7.470 | 81.2 |

fit: gpu p50 = 1.070 ms + 67.04 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 232718, for 8 ms (half budget): 103383
cpu fit: cpu p50 = 0.233 ms + 0.05 ns/dot x dots (R^2 0.695)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.244 | 2.255 | 0.006 | 0.489 | 0.005 | 3.472 | 1121.6 |
| 5001 | 3 | 2.380 | 2.396 | 0.013 | 0.488 | 0.005 | 3.599 | 475.9 |
| 10001 | 3 | 2.649 | 2.666 | 0.018 | 0.490 | 0.005 | 3.846 | 264.9 |
| 20001 | 3 | 3.293 | 3.322 | 0.032 | 0.488 | 0.005 | 4.479 | 164.6 |
| 40001 | 5 | 4.743 | 4.771 | 0.044 | 0.489 | 0.005 | 5.921 | 118.6 |
| 80001 | 3 | 7.515 | 7.574 | 0.051 | 0.497 | 0.005 | 8.681 | 93.9 |

fit: gpu p50 = 2.014 ms + 68.40 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 214256, for 8 ms (half budget): 87510
cpu fit: cpu p50 = 0.488 ms + 0.11 ns/dot x dots (R^2 0.794)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.004 | 1.014 | 0.007 | 0.233 | 0.005 | 1.967 | 501.6 |
| 5001 | 3 | 1.158 | 1.169 | 0.011 | 0.233 | 0.005 | 2.121 | 231.5 |
| 10001 | 3 | 1.504 | 1.516 | 0.010 | 0.233 | 0.005 | 2.465 | 150.4 |
| 20001 | 3 | 2.200 | 2.212 | 0.010 | 0.234 | 0.005 | 3.164 | 110.0 |
| 40001 | 3 | 3.571 | 3.620 | 0.029 | 0.238 | 0.005 | 4.543 | 89.3 |
| 80001 | 3 | 6.293 | 6.345 | 0.031 | 0.239 | 0.005 | 7.254 | 78.7 |

fit: gpu p50 = 0.837 ms + 68.21 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 232133, for 8 ms (half budget): 105021
cpu fit: cpu p50 = 0.233 ms + 0.09 ns/dot x dots (R^2 0.852)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.538 | 1.627 | 0.091 | 0.487 | 0.005 | 2.747 | 768.7 |
| 5001 | 3 | 1.443 | 1.631 | 0.023 | 0.487 | 0.005 | 2.701 | 288.6 |
| 10001 | 3 | 1.838 | 1.863 | 0.020 | 0.487 | 0.005 | 3.058 | 183.8 |
| 20001 | 3 | 2.552 | 2.572 | 0.012 | 0.485 | 0.005 | 3.771 | 127.6 |
| 40001 | 3 | 3.935 | 3.968 | 0.012 | 0.486 | 0.005 | 5.153 | 98.4 |
| 80001 | 3 | 6.633 | 6.680 | 0.016 | 0.490 | 0.005 | 7.861 | 82.9 |

fit: gpu p50 = 1.224 ms + 67.49 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 228880, for 8 ms (half budget): 100408
cpu fit: cpu p50 = 0.486 ms + 0.04 ns/dot x dots (R^2 0.533)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.336 | 1.346 | 0.006 | 0.233 | 0.005 | 2.297 | 667.7 |
| 5001 | 3 | 1.465 | 1.478 | 0.010 | 0.234 | 0.005 | 2.423 | 293.0 |
| 10001 | 3 | 1.815 | 1.828 | 0.007 | 0.233 | 0.005 | 2.759 | 181.5 |
| 20001 | 3 | 2.779 | 2.789 | 0.011 | 0.234 | 0.005 | 3.737 | 138.9 |
| 40001 | 3 | 4.724 | 4.754 | 0.025 | 0.236 | 0.005 | 5.668 | 118.1 |
| 80001 | 3 | 7.930 | 8.589 | 0.252 | 0.238 | 0.005 | 8.483 | 99.1 |

fit: gpu p50 = 1.078 ms + 86.52 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 180220, for 8 ms (half budget): 80010
cpu fit: cpu p50 = 0.233 ms + 0.07 ns/dot x dots (R^2 0.925)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.247 | 2.261 | 0.008 | 0.487 | 0.005 | 3.464 | 1122.8 |
| 5001 | 3 | 2.397 | 2.415 | 0.007 | 0.488 | 0.005 | 3.605 | 479.3 |
| 10001 | 3 | 2.844 | 2.866 | 0.013 | 0.488 | 0.005 | 4.031 | 284.3 |
| 20001 | 3 | 3.832 | 3.856 | 0.003 | 0.492 | 0.005 | 5.016 | 191.6 |
| 40001 | 3 | 5.782 | 5.830 | 0.009 | 0.494 | 0.005 | 6.984 | 144.5 |
| 80001 | 3 | 8.581 | 9.626 | 0.300 | 0.497 | 0.005 | 9.599 | 107.3 |

fit: gpu p50 = 2.106 ms + 83.08 ns/dot x dots (R^2 0.994); dots for a 16.7 ms frame alone: 175294, for 8 ms (half budget): 70938
cpu fit: cpu p50 = 0.488 ms + 0.13 ns/dot x dots (R^2 0.918)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x401 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 4.699 | 4.799 | 0.152 | 0.523 | 0.016 | 5.969 | 117.5 |

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / ring x41 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 4.691 | 5.672 | 0.006 | 0.493 | 0.003 | 5.929 | 117.3 |

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.02 | 0.5 | 0 | 0.853 | 57.46 | 1.000 | 124392 | 0.232 | 0.06 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.02 | 0.5 | 1 | 1.172 | 57.47 | 0.999 | 118798 | 0.486 | 0.24 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.02 | 1 | 0 | 1.102 | 59.49 | 0.997 | 115955 | 0.238 | 0.01 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.02 | 1 | 1 | 2.030 | 60.96 | 0.998 | 97945 | 0.488 | 0.04 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.034 | 0.5 | 0 | 0.845 | 62.06 | 1.000 | 115300 | 0.232 | 0.08 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.034 | 0.5 | 1 | 1.222 | 61.29 | 0.997 | 110605 | 0.487 | 0.03 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.070 | 67.04 | 0.997 | 103383 | 0.233 | 0.05 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 2.014 | 68.40 | 0.999 | 87510 | 0.488 | 0.11 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.06 | 0.5 | 0 | 0.837 | 68.21 | 1.000 | 105021 | 0.233 | 0.09 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.06 | 0.5 | 1 | 1.224 | 67.49 | 0.997 | 100408 | 0.486 | 0.04 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.06 | 1 | 0 | 1.078 | 86.52 | 0.998 | 80010 | 0.233 | 0.07 |
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | ring | 0.06 | 1 | 1 | 2.106 | 83.08 | 0.994 | 70938 | 0.488 | 0.13 |
