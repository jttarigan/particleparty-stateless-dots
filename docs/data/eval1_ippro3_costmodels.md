# Bench summary (224 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x1001 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 6.198 | 6.313 | 0.002 | 1.257 | 0.124 | 8.985 | 155.0 |

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.321 | 1.326 | 0.003 | 0.581 | 0.012 | 2.839 | 660.1 |
| 5001 | 3 | 1.518 | 1.526 | 0.003 | 0.586 | 0.013 | 3.047 | 303.6 |
| 10001 | 3 | 1.872 | 1.883 | 0.004 | 0.593 | 0.013 | 3.444 | 187.2 |
| 20001 | 3 | 2.584 | 2.594 | 0.004 | 0.607 | 0.013 | 4.163 | 129.2 |
| 40001 | 3 | 4.025 | 4.042 | 0.003 | 0.603 | 0.013 | 5.622 | 100.6 |
| 80001 | 3 | 6.846 | 6.912 | 0.200 | 0.610 | 0.013 | 8.335 | 85.6 |

fit: gpu p50 = 1.169 ms + 71.02 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 218269, for 8 ms (half budget): 96183
cpu fit: cpu p50 = 0.588 ms + 0.32 ns/dot x dots (R^2 0.650)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.797 | 4.100 | 0.000 | 0.706 | 0.010 | 3.591 | 898.0 |
| 5001 | 3 | 2.008 | 2.024 | 0.002 | 1.049 | 0.013 | 3.884 | 401.5 |
| 10001 | 3 | 2.386 | 2.403 | 0.006 | 1.026 | 0.012 | 4.181 | 238.6 |
| 20001 | 3 | 3.093 | 3.108 | 0.001 | 1.075 | 0.014 | 5.159 | 154.6 |
| 40001 | 3 | 4.542 | 4.561 | 0.004 | 1.080 | 0.015 | 6.656 | 113.5 |
| 80001 | 3 | 6.289 | 7.427 | 0.133 | 1.092 | 0.015 | 8.404 | 78.6 |

fit: gpu p50 = 1.826 ms + 58.32 ns/dot x dots (R^2 0.985); dots for a 16.7 ms frame alone: 254520, for 8 ms (half budget): 105857
cpu fit: cpu p50 = 0.938 ms + 2.55 ns/dot x dots (R^2 0.261)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.596 | 1.602 | 0.002 | 0.590 | 0.014 | 3.183 | 797.4 |
| 5001 | 3 | 1.786 | 1.793 | 0.001 | 0.585 | 0.013 | 3.351 | 357.2 |
| 10001 | 3 | 2.126 | 2.134 | 0.001 | 0.619 | 0.013 | 3.718 | 212.6 |
| 20001 | 3 | 2.807 | 2.817 | 0.003 | 0.594 | 0.013 | 4.413 | 140.3 |
| 40001 | 3 | 4.331 | 4.348 | 0.003 | 0.603 | 0.015 | 5.995 | 108.3 |
| 80001 | 3 | 6.404 | 7.397 | 0.187 | 0.613 | 0.015 | 7.815 | 80.0 |

fit: gpu p50 = 1.538 ms + 62.57 ns/dot x dots (R^2 0.993); dots for a 16.7 ms frame alone: 241853, for 8 ms (half budget): 103284
cpu fit: cpu p50 = 0.595 ms + 0.23 ns/dot x dots (R^2 0.270)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.077 | 3.092 | 0.011 | 1.075 | 0.014 | 5.139 | 1537.7 |
| 5001 | 3 | 3.272 | 3.284 | 0.008 | 1.072 | 0.015 | 5.403 | 654.3 |
| 10001 | 3 | 3.695 | 3.721 | 0.013 | 1.109 | 0.015 | 5.881 | 369.5 |
| 20001 | 3 | 4.535 | 4.559 | 0.005 | 1.083 | 0.015 | 6.651 | 226.8 |
| 40001 | 3 | 6.143 | 6.190 | 0.004 | 1.100 | 0.016 | 8.312 | 153.6 |
| 80001 | 3 | 6.286 | 8.196 | 0.127 | 1.091 | 0.015 | 8.632 | 78.6 |

fit: gpu p50 = 3.365 ms + 43.44 ns/dot x dots (R^2 0.828); dots for a 16.7 ms frame alone: 306259, for 8 ms (half budget): 106695
cpu fit: cpu p50 = 1.084 ms + 0.16 ns/dot x dots (R^2 0.104)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.322 | 1.328 | 0.002 | 0.583 | 0.013 | 2.847 | 660.8 |
| 5001 | 3 | 1.527 | 1.534 | 0.002 | 0.586 | 0.012 | 3.057 | 305.3 |
| 10001 | 3 | 1.906 | 1.914 | 0.001 | 0.589 | 0.013 | 3.455 | 190.6 |
| 20001 | 3 | 2.656 | 2.664 | 0.004 | 0.598 | 0.013 | 4.209 | 132.8 |
| 40001 | 3 | 4.164 | 4.178 | 0.001 | 0.598 | 0.013 | 5.747 | 104.1 |
| 80001 | 3 | 6.585 | 7.169 | 0.008 | 0.609 | 0.014 | 8.153 | 82.3 |

fit: gpu p50 = 1.247 ms + 68.01 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 226780, for 8 ms (half budget): 99296
cpu fit: cpu p50 = 0.585 ms + 0.31 ns/dot x dots (R^2 0.897)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.810 | 1.830 | 0.002 | 1.041 | 0.013 | 3.650 | 904.4 |
| 5001 | 3 | 2.015 | 2.032 | 0.001 | 1.050 | 0.013 | 3.885 | 402.9 |
| 10001 | 3 | 2.416 | 2.432 | 0.005 | 0.879 | 0.012 | 4.210 | 241.6 |
| 20001 | 3 | 3.162 | 3.178 | 0.003 | 1.071 | 0.013 | 5.225 | 158.1 |
| 40001 | 3 | 4.670 | 4.688 | 0.003 | 1.079 | 0.014 | 6.793 | 116.7 |
| 80001 | 3 | 6.297 | 7.663 | 0.162 | 1.089 | 0.015 | 8.415 | 78.7 |

fit: gpu p50 = 1.864 ms + 58.50 ns/dot x dots (R^2 0.978); dots for a 16.7 ms frame alone: 253082, for 8 ms (half budget): 104884
cpu fit: cpu p50 = 1.003 ms + 1.20 ns/dot x dots (R^2 0.209)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.598 | 1.604 | 0.001 | 0.587 | 0.013 | 3.142 | 798.7 |
| 5001 | 3 | 1.791 | 1.799 | 0.002 | 0.602 | 0.014 | 3.408 | 358.1 |
| 10001 | 3 | 2.151 | 2.160 | 0.002 | 0.595 | 0.014 | 3.768 | 215.1 |
| 20001 | 3 | 2.960 | 2.973 | 0.006 | 0.599 | 0.013 | 4.588 | 148.0 |
| 40001 | 3 | 4.625 | 4.654 | 0.210 | 0.599 | 0.014 | 6.250 | 115.6 |
| 80001 | 3 | 6.168 | 7.556 | 0.840 | 0.605 | 0.015 | 7.622 | 77.1 |

fit: gpu p50 = 1.638 ms + 60.28 ns/dot x dots (R^2 0.971); dots for a 16.7 ms frame alone: 249366, for 8 ms (half budget): 105536
cpu fit: cpu p50 = 0.594 ms + 0.13 ns/dot x dots (R^2 0.429)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.083 | 3.097 | 0.009 | 1.070 | 0.015 | 5.145 | 1540.8 |
| 5001 | 3 | 3.305 | 3.336 | 0.004 | 1.084 | 0.015 | 5.420 | 660.9 |
| 10001 | 3 | 3.857 | 3.879 | 0.001 | 1.084 | 0.015 | 6.008 | 385.7 |
| 20001 | 3 | 4.570 | 4.776 | 0.015 | 1.086 | 0.016 | 6.805 | 228.5 |
| 40001 | 5 | 6.404 | 6.476 | 0.015 | 1.095 | 0.016 | 8.601 | 160.1 |
| 80001 | 3 | 6.467 | 7.865 | 0.180 | 1.096 | 0.015 | 8.757 | 80.8 |

fit: gpu p50 = 3.420 ms + 45.63 ns/dot x dots (R^2 0.817); dots for a 16.7 ms frame alone: 290349, for 8 ms (half budget): 100355
cpu fit: cpu p50 = 1.079 ms + 0.25 ns/dot x dots (R^2 0.634)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.325 | 1.330 | 0.002 | 0.586 | 0.013 | 2.869 | 661.9 |
| 5001 | 3 | 1.542 | 1.548 | 0.003 | 0.586 | 0.012 | 3.062 | 308.4 |
| 10001 | 3 | 1.959 | 1.968 | 0.006 | 0.591 | 0.013 | 3.523 | 195.9 |
| 20001 | 3 | 2.759 | 2.768 | 0.002 | 0.590 | 0.013 | 4.313 | 137.9 |
| 40001 | 3 | 4.376 | 4.391 | 0.005 | 0.603 | 0.013 | 5.952 | 109.4 |
| 80001 | 3 | 6.438 | 7.448 | 0.100 | 0.608 | 0.014 | 7.798 | 80.5 |

fit: gpu p50 = 1.327 ms + 66.45 ns/dot x dots (R^2 0.988); dots for a 16.7 ms frame alone: 230884, for 8 ms (half budget): 100413
cpu fit: cpu p50 = 0.586 ms + 0.30 ns/dot x dots (R^2 0.913)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.813 | 1.829 | 0.002 | 1.034 | 0.013 | 3.644 | 906.3 |
| 5001 | 3 | 2.030 | 2.046 | 0.001 | 1.052 | 0.013 | 3.928 | 405.9 |
| 10001 | 3 | 2.471 | 2.489 | 0.005 | 0.843 | 0.013 | 4.273 | 247.1 |
| 20001 | 3 | 3.270 | 3.287 | 0.002 | 1.074 | 0.014 | 5.349 | 163.5 |
| 40001 | 3 | 4.882 | 4.903 | 0.003 | 1.084 | 0.015 | 7.012 | 122.1 |
| 80001 | 3 | 6.193 | 7.936 | 0.167 | 1.085 | 0.015 | 8.292 | 77.4 |

fit: gpu p50 = 1.940 ms + 57.46 ns/dot x dots (R^2 0.956); dots for a 16.7 ms frame alone: 256341, for 8 ms (half budget): 105464
cpu fit: cpu p50 = 0.994 ms + 1.33 ns/dot x dots (R^2 0.181)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.604 | 1.610 | 0.001 | 0.586 | 0.013 | 3.150 | 801.4 |
| 5001 | 3 | 1.827 | 1.834 | 0.001 | 0.589 | 0.013 | 3.419 | 365.2 |
| 10001 | 3 | 2.372 | 2.385 | 0.003 | 0.596 | 0.014 | 3.986 | 237.1 |
| 20001 | 3 | 3.452 | 3.481 | 0.010 | 0.599 | 0.014 | 5.071 | 172.6 |
| 40001 | 3 | 5.570 | 5.614 | 0.015 | 0.649 | 0.015 | 7.254 | 139.3 |
| 80001 | 3 | 6.532 | 7.345 | 0.043 | 0.609 | 0.015 | 8.066 | 81.7 |

fit: gpu p50 = 1.833 ms + 65.97 ns/dot x dots (R^2 0.911); dots for a 16.7 ms frame alone: 224894, for 8 ms (half budget): 93476
cpu fit: cpu p50 = 0.594 ms + 0.41 ns/dot x dots (R^2 0.268)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.106 | 3.119 | 0.009 | 1.081 | 0.015 | 5.213 | 1552.3 |
| 5001 | 3 | 3.520 | 3.544 | 0.006 | 1.078 | 0.014 | 5.632 | 703.8 |
| 10001 | 3 | 4.150 | 4.211 | 0.011 | 1.075 | 0.015 | 6.193 | 414.9 |
| 20001 | 3 | 5.225 | 5.312 | 0.013 | 1.090 | 0.016 | 7.395 | 261.2 |
| 40001 | 3 | 6.250 | 7.404 | 0.163 | 1.118 | 0.015 | 8.433 | 156.2 |
| 80001 | 3 | 6.230 | 7.878 | 0.068 | 1.093 | 0.015 | 8.656 | 77.9 |

fit: gpu p50 = 3.723 ms + 39.12 ns/dot x dots (R^2 0.732); dots for a 16.7 ms frame alone: 330954, for 8 ms (half budget): 109330
cpu fit: cpu p50 = 1.082 ms + 0.28 ns/dot x dots (R^2 0.282)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x401 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 6.330 | 6.467 | 0.026 | 1.208 | 0.053 | 8.873 | 158.3 |

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x41 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 6.299 | 6.382 | 0.006 | 1.047 | 0.009 | 7.186 | 157.5 |

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.02 | 0.5 | 0 | 1.169 | 71.02 | 1.000 | 96183 | 0.588 | 0.32 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.02 | 0.5 | 1 | 1.826 | 58.32 | 0.985 | 105857 | 0.938 | 2.55 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.02 | 1 | 0 | 1.538 | 62.57 | 0.993 | 103284 | 0.595 | 0.23 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.02 | 1 | 1 | 3.365 | 43.44 | 0.828 | 106695 | 1.084 | 0.16 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.034 | 0.5 | 0 | 1.247 | 68.01 | 0.997 | 99296 | 0.585 | 0.31 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.034 | 0.5 | 1 | 1.864 | 58.50 | 0.978 | 104884 | 1.003 | 1.20 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.638 | 60.28 | 0.971 | 105536 | 0.594 | 0.13 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 3.420 | 45.63 | 0.817 | 100355 | 1.079 | 0.25 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.06 | 0.5 | 0 | 1.327 | 66.45 | 0.988 | 100413 | 0.586 | 0.30 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.06 | 0.5 | 1 | 1.940 | 57.46 | 0.956 | 105464 | 0.994 | 1.33 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.06 | 1 | 0 | 1.833 | 65.97 | 0.911 | 93476 | 0.594 | 0.41 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.06 | 1 | 1 | 3.723 | 39.12 | 0.732 | 109330 | 1.082 | 0.28 |
