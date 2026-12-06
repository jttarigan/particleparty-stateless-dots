# Bench summary (168 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.600 | 1.607 | 0.001 | 0.726 | 0.014 | 3.236 | 799.6 |
| 5001 | 3 | 1.668 | 1.683 | 0.002 | 0.731 | 0.015 | 3.356 | 333.6 |
| 10001 | 3 | 1.835 | 1.864 | 0.003 | 0.730 | 0.014 | 3.534 | 183.5 |
| 20001 | 3 | 2.275 | 2.301 | 0.001 | 0.734 | 0.015 | 3.976 | 113.7 |
| 40001 | 3 | 3.244 | 3.264 | 0.004 | 0.738 | 0.015 | 4.961 | 81.1 |
| 80001 | 3 | 5.192 | 5.218 | 0.005 | 0.752 | 0.015 | 6.926 | 64.9 |
| 102401 | 3 | 6.270 | 6.296 | 0.003 | 0.756 | 0.016 | 8.014 | 61.2 |

fit: gpu p50 = 1.404 ms + 47.25 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 323113, for 8 ms (half budget): 139608
cpu fit: cpu p50 = 0.727 ms + 0.29 ns/dot x dots (R^2 0.981)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.079 | 4.896 | 0.004 | 1.135 | 0.012 | 4.910 | 1538.6 |
| 5001 | 3 | 3.204 | 3.240 | 0.008 | 1.208 | 0.015 | 5.339 | 640.6 |
| 10001 | 3 | 3.509 | 3.543 | 0.009 | 1.212 | 0.016 | 5.666 | 350.9 |
| 20001 | 3 | 3.888 | 4.100 | 0.010 | 1.227 | 0.016 | 6.228 | 194.4 |
| 40001 | 3 | 5.044 | 5.115 | 0.016 | 1.238 | 0.016 | 7.399 | 126.1 |
| 80001 | 3 | 6.419 | 7.047 | 0.246 | 1.242 | 0.017 | 8.760 | 80.2 |
| 102401 | 3 | 5.920 | 8.024 | 0.300 | 1.240 | 0.016 | 8.298 | 57.8 |

fit: gpu p50 = 3.234 ms + 32.48 ns/dot x dots (R^2 0.900); dots for a 16.7 ms frame alone: 413635, for 8 ms (half budget): 146732
cpu fit: cpu p50 = 1.192 ms + 0.61 ns/dot x dots (R^2 0.420)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.496 | 1.503 | 0.001 | 1.708 | 0.012 | 4.588 | 747.4 |
| 5001 | 3 | 1.566 | 1.578 | 0.001 | 1.702 | 0.004 | 4.310 | 313.2 |
| 10001 | 3 | 1.710 | 1.717 | 0.001 | 2.195 | 0.003 | 5.088 | 171.0 |
| 20001 | 3 | 2.131 | 2.153 | 0.005 | 2.916 | 0.002 | 5.935 | 106.6 |
| 40001 | 3 | 3.068 | 3.086 | 0.003 | 3.992 | 0.002 | 7.966 | 76.7 |
| 80001 | 3 | 4.867 | 4.891 | 0.002 | 7.901 | 0.004 | 13.858 | 60.8 |
| 102401 | 3 | 5.841 | 5.866 | 0.003 | 10.083 | 0.004 | 17.059 | 57.0 |

fit: gpu p50 = 1.321 ms + 44.08 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 348219, for 8 ms (half budget): 151528
cpu fit: cpu p50 = 1.257 ms + 83.63 ns/dot x dots (R^2 0.992)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.958 | 4.259 | 0.002 | 1.950 | 0.010 | 6.056 | 1478.2 |
| 5001 | 3 | 3.088 | 3.110 | 0.007 | 2.387 | 0.011 | 6.638 | 617.5 |
| 10001 | 3 | 3.381 | 3.408 | 0.007 | 3.111 | 0.004 | 7.318 | 338.1 |
| 20001 | 3 | 3.766 | 3.954 | 0.153 | 3.770 | 0.003 | 8.499 | 188.3 |
| 40001 | 3 | 4.841 | 4.899 | 0.027 | 4.064 | 0.002 | 9.951 | 121.0 |
| 80001 | 3 | 6.676 | 6.740 | 0.003 | 7.963 | 0.004 | 15.744 | 83.4 |
| 102401 | 3 | 7.646 | 7.726 | 0.011 | 10.177 | 0.004 | 18.484 | 74.7 |

fit: gpu p50 = 2.880 ms + 47.02 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 293285, for 8 ms (half budget): 108894
cpu fit: cpu p50 = 1.915 ms + 77.17 ns/dot x dots (R^2 0.977)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x8 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.478 | 1.502 | 0.006 | 1.316 | 0.013 | 3.857 | 738.7 |
| 5001 | 3 | 1.566 | 1.572 | 0.007 | 1.613 | 0.013 | 4.252 | 313.1 |
| 10001 | 3 | 1.712 | 1.719 | 0.001 | 1.586 | 0.011 | 4.394 | 171.1 |
| 20001 | 3 | 2.137 | 2.153 | 0.001 | 1.423 | 0.004 | 4.489 | 106.8 |
| 40001 | 3 | 3.052 | 3.082 | 0.007 | 1.695 | 0.003 | 5.811 | 76.3 |
| 80001 | 3 | 4.829 | 4.878 | 0.013 | 4.084 | 0.005 | 9.760 | 60.4 |
| 102401 | 3 | 5.829 | 5.861 | 0.005 | 4.537 | 0.006 | 11.754 | 56.9 |

fit: gpu p50 = 1.318 ms + 43.87 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 349980, for 8 ms (half budget): 152336
cpu fit: cpu p50 = 1.093 ms + 33.16 ns/dot x dots (R^2 0.918)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x8 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.959 | 5.135 | 0.001 | 1.458 | 0.011 | 5.679 | 1478.6 |
| 5001 | 3 | 3.079 | 3.112 | 0.005 | 1.903 | 0.014 | 6.296 | 615.7 |
| 10001 | 3 | 3.404 | 3.435 | 0.066 | 2.125 | 0.012 | 6.596 | 340.4 |
| 20001 | 3 | 3.850 | 3.974 | 0.118 | 1.357 | 0.004 | 6.219 | 192.5 |
| 40001 | 3 | 4.840 | 4.931 | 0.010 | 1.855 | 0.003 | 7.928 | 121.0 |
| 80001 | 3 | 6.640 | 6.717 | 0.021 | 2.885 | 0.005 | 11.895 | 83.0 |
| 102401 | 3 | 7.217 | 7.704 | 0.721 | 4.314 | 0.005 | 12.821 | 70.5 |

fit: gpu p50 = 2.951 ms + 43.69 ns/dot x dots (R^2 0.994); dots for a 16.7 ms frame alone: 314021, for 8 ms (half budget): 115574
cpu fit: cpu p50 = 1.410 ms + 23.24 ns/dot x dots (R^2 0.796)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.594 | 1.599 | 0.001 | 0.590 | 0.012 | 3.132 | 796.4 |
| 5001 | 3 | 1.787 | 1.793 | 0.001 | 0.597 | 0.012 | 3.366 | 357.4 |
| 10001 | 3 | 2.145 | 2.153 | 0.001 | 0.597 | 0.012 | 3.713 | 214.5 |
| 20001 | 3 | 2.946 | 2.960 | 0.013 | 0.609 | 0.013 | 4.592 | 147.3 |
| 40001 | 3 | 4.616 | 4.641 | 0.016 | 0.618 | 0.014 | 6.295 | 115.4 |
| 80001 | 3 | 6.090 | 7.515 | 0.235 | 0.625 | 0.015 | 7.595 | 76.1 |
| 102401 | 3 | 6.555 | 7.353 | 0.180 | 0.615 | 0.013 | 8.070 | 64.0 |

fit: gpu p50 = 1.776 ms + 51.27 ns/dot x dots (R^2 0.958); dots for a 16.7 ms frame alone: 290517, for 8 ms (half budget): 121398
cpu fit: cpu p50 = 0.598 ms + 0.27 ns/dot x dots (R^2 0.653)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.053 | 4.125 | 0.004 | 1.006 | 0.012 | 4.727 | 1525.8 |
| 5001 | 3 | 3.303 | 3.330 | 0.000 | 1.090 | 0.015 | 5.457 | 660.5 |
| 10001 | 3 | 3.848 | 3.866 | 0.016 | 1.089 | 0.015 | 5.999 | 384.7 |
| 20001 | 3 | 4.573 | 4.771 | 0.007 | 1.095 | 0.014 | 6.818 | 228.7 |
| 40001 | 3 | 6.404 | 6.479 | 0.017 | 1.110 | 0.016 | 8.614 | 160.1 |
| 80001 | 3 | 6.368 | 7.839 | 0.143 | 1.090 | 0.015 | 8.672 | 79.6 |
| 102401 | 3 | 6.266 | 8.118 | 0.066 | 1.094 | 0.015 | 8.667 | 61.2 |

fit: gpu p50 = 3.622 ms + 32.62 ns/dot x dots (R^2 0.745); dots for a 16.7 ms frame alone: 399984, for 8 ms (half budget): 134209
cpu fit: cpu p50 = 1.070 ms + 0.34 ns/dot x dots (R^2 0.150)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | compute | 0 | flow | ring | 0.034 | 1 | 0 | 1.404 | 47.25 | 0.999 | 139608 | 0.727 | 0.29 |
| iPad8,5 | Apple A12X GPU | compute | 0 | flow | ring | 0.034 | 1 | 1 | 3.234 | 32.48 | 0.900 | 146732 | 1.192 | 0.61 |
| iPad8,5 | Apple A12X GPU | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 1.321 | 44.08 | 0.999 | 151528 | 1.257 | 83.63 |
| iPad8,5 | Apple A12X GPU | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 2.880 | 47.02 | 0.999 | 108894 | 1.915 | 77.17 |
| iPad8,5 | Apple A12X GPU | cpu | 8 | flow | ring | 0.034 | 1 | 0 | 1.318 | 43.87 | 0.999 | 152336 | 1.093 | 33.16 |
| iPad8,5 | Apple A12X GPU | cpu | 8 | flow | ring | 0.034 | 1 | 1 | 2.951 | 43.69 | 0.994 | 115574 | 1.410 | 23.24 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.776 | 51.27 | 0.958 | 121398 | 0.598 | 0.27 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 3.622 | 32.62 | 0.745 | 134209 | 1.070 | 0.34 |
