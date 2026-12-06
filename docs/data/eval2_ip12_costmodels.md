# Bench summary (168 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.748 | 1.772 | 0.012 | 0.292 | 0.006 | 2.916 | 873.6 |
| 5001 | 3 | 1.901 | 1.923 | 0.032 | 0.296 | 0.006 | 3.096 | 380.2 |
| 10001 | 3 | 2.090 | 2.125 | 0.035 | 0.295 | 0.006 | 3.298 | 209.0 |
| 20001 | 3 | 2.675 | 2.709 | 0.023 | 0.300 | 0.006 | 3.889 | 133.7 |
| 40001 | 3 | 4.157 | 4.231 | 0.067 | 0.300 | 0.006 | 5.415 | 103.9 |
| 80001 | 3 | 7.274 | 7.373 | 0.031 | 0.309 | 0.006 | 8.544 | 90.9 |
| 102401 | 3 | 9.038 | 9.123 | 0.021 | 0.313 | 0.006 | 10.316 | 88.3 |

fit: gpu p50 = 1.404 ms + 73.47 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 207791, for 8 ms (half budget): 89784
cpu fit: cpu p50 = 0.294 ms + 0.19 ns/dot x dots (R^2 0.960)

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.063 | 3.290 | 0.001 | 0.604 | 0.006 | 4.671 | 1530.6 |
| 5001 | 3 | 3.180 | 3.211 | 0.021 | 0.632 | 0.006 | 4.812 | 635.8 |
| 10001 | 3 | 3.465 | 3.620 | 0.016 | 0.629 | 0.006 | 5.088 | 346.5 |
| 20001 | 3 | 4.259 | 4.379 | 0.314 | 0.624 | 0.006 | 5.897 | 212.9 |
| 40001 | 3 | 5.868 | 6.021 | 0.382 | 0.632 | 0.006 | 7.552 | 146.7 |
| 80001 | 3 | 9.034 | 9.147 | 0.048 | 0.632 | 0.006 | 10.699 | 112.9 |
| 102401 | 3 | 10.737 | 10.880 | 0.025 | 0.637 | 0.006 | 12.463 | 104.9 |

fit: gpu p50 = 2.776 ms + 77.76 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 178678, for 8 ms (half budget): 67179
cpu fit: cpu p50 = 0.621 ms + 0.16 ns/dot x dots (R^2 0.357)

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.688 | 1.694 | 0.005 | 1.293 | 0.006 | 3.796 | 843.4 |
| 5001 | 3 | 1.814 | 1.832 | 0.010 | 2.297 | 0.004 | 4.930 | 362.7 |
| 10001 | 3 | 1.964 | 1.981 | 0.007 | 2.534 | 0.003 | 5.138 | 196.4 |
| 20001 | 3 | 2.467 | 2.490 | 0.006 | 2.851 | 0.001 | 6.047 | 123.4 |
| 40001 | 3 | 3.865 | 3.898 | 0.005 | 3.632 | 0.001 | 8.124 | 96.6 |
| 80001 | 3 | 6.761 | 6.836 | 0.008 | 6.495 | 0.003 | 13.975 | 84.5 |
| 102401 | 3 | 8.346 | 8.418 | 0.006 | 8.616 | 0.003 | 17.989 | 81.5 |

fit: gpu p50 = 1.343 ms + 67.49 ns/dot x dots (R^2 0.996); dots for a 16.7 ms frame alone: 227110, for 8 ms (half budget): 98642
cpu fit: cpu p50 = 1.530 ms + 65.57 ns/dot x dots (R^2 0.977)

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.997 | 3.262 | 0.029 | 1.604 | 0.006 | 5.357 | 1498.0 |
| 5001 | 3 | 3.086 | 3.108 | 0.033 | 2.132 | 0.004 | 6.128 | 617.0 |
| 10001 | 3 | 3.342 | 3.463 | 0.032 | 2.924 | 0.004 | 6.987 | 334.1 |
| 20001 | 3 | 4.024 | 4.194 | 0.025 | 3.718 | 0.002 | 8.457 | 201.2 |
| 40001 | 3 | 5.481 | 5.631 | 0.017 | 5.029 | 0.002 | 11.476 | 137.0 |
| 80001 | 3 | 8.449 | 8.570 | 0.014 | 8.156 | 0.003 | 17.467 | 105.6 |
| 102401 | 3 | 10.055 | 10.214 | 0.013 | 8.221 | 0.003 | 19.129 | 98.2 |

fit: gpu p50 = 2.695 ms + 71.57 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 195255, for 8 ms (half budget): 74117
cpu fit: cpu p50 = 2.037 ms + 67.55 ns/dot x dots (R^2 0.963)

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.688 | 1.696 | 0.007 | 0.761 | 0.006 | 3.267 | 843.5 |
| 5001 | 3 | 1.812 | 1.835 | 0.006 | 1.236 | 0.006 | 3.946 | 362.3 |
| 10001 | 3 | 1.959 | 1.974 | 0.005 | 1.377 | 0.005 | 4.357 | 195.9 |
| 20001 | 3 | 2.475 | 2.531 | 0.010 | 1.830 | 0.005 | 5.052 | 123.7 |
| 40001 | 3 | 3.855 | 3.983 | 0.019 | 2.068 | 0.002 | 6.748 | 96.4 |
| 80001 | 3 | 6.710 | 6.829 | 0.013 | 2.546 | 0.002 | 10.900 | 83.9 |
| 102401 | 3 | 8.315 | 8.405 | 0.010 | 2.955 | 0.003 | 13.682 | 81.2 |

fit: gpu p50 = 1.346 ms + 67.04 ns/dot x dots (R^2 0.996); dots for a 16.7 ms frame alone: 228563, for 8 ms (half budget): 99246
cpu fit: cpu p50 = 1.140 ms + 18.48 ns/dot x dots (R^2 0.908)

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.995 | 3.273 | 0.010 | 1.071 | 0.006 | 4.934 | 1496.6 |
| 5001 | 3 | 3.085 | 3.104 | 0.008 | 1.567 | 0.006 | 5.580 | 616.9 |
| 10001 | 3 | 3.328 | 3.461 | 0.062 | 2.321 | 0.008 | 6.294 | 332.7 |
| 20001 | 3 | 4.076 | 4.199 | 0.025 | 2.018 | 0.006 | 6.944 | 203.8 |
| 40001 | 3 | 5.559 | 5.722 | 0.049 | 1.847 | 0.002 | 8.484 | 139.0 |
| 80001 | 3 | 8.399 | 8.558 | 0.036 | 2.385 | 0.003 | 12.854 | 105.0 |
| 102401 | 3 | 10.012 | 10.184 | 0.036 | 3.098 | 0.003 | 15.763 | 97.8 |

fit: gpu p50 = 2.718 ms + 71.03 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 196431, for 8 ms (half budget): 74362
cpu fit: cpu p50 = 1.550 ms + 13.32 ns/dot x dots (R^2 0.663)

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.810 | 1.834 | 0.008 | 0.231 | 0.006 | 2.841 | 904.7 |
| 5001 | 3 | 1.953 | 1.980 | 0.014 | 0.235 | 0.006 | 3.013 | 390.5 |
| 10001 | 3 | 2.195 | 2.220 | 0.013 | 0.233 | 0.006 | 3.276 | 219.5 |
| 20001 | 3 | 2.899 | 2.924 | 0.009 | 0.238 | 0.006 | 4.025 | 145.0 |
| 40001 | 3 | 4.681 | 4.732 | 0.019 | 0.239 | 0.006 | 5.798 | 117.0 |
| 80001 | 3 | 8.188 | 8.243 | 0.024 | 0.238 | 0.006 | 9.356 | 102.3 |
| 102401 | 3 | 10.110 | 10.189 | 0.029 | 0.241 | 0.006 | 11.264 | 98.7 |

fit: gpu p50 = 1.430 ms + 84.14 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 181123, for 8 ms (half budget): 78082
cpu fit: cpu p50 = 0.234 ms + 0.07 ns/dot x dots (R^2 0.595)

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.087 | 3.356 | 0.017 | 0.540 | 0.006 | 4.551 | 1543.0 |
| 5001 | 3 | 3.238 | 3.260 | 0.026 | 0.567 | 0.006 | 4.684 | 647.4 |
| 10001 | 3 | 3.574 | 3.644 | 0.036 | 0.562 | 0.006 | 5.028 | 357.4 |
| 20001 | 3 | 4.440 | 4.571 | 0.041 | 0.560 | 0.006 | 5.920 | 222.0 |
| 40001 | 3 | 6.322 | 6.438 | 0.018 | 0.564 | 0.006 | 7.836 | 158.1 |
| 80001 | 3 | 9.846 | 9.992 | 0.010 | 0.553 | 0.006 | 11.379 | 123.1 |
| 102401 | 3 | 11.773 | 11.897 | 0.017 | 0.560 | 0.006 | 13.300 | 115.0 |

fit: gpu p50 = 2.784 ms + 87.88 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 158025, for 8 ms (half budget): 59362
cpu fit: cpu p50 = 0.558 ms + 0.01 ns/dot x dots (R^2 0.001)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | compute | 0 | flow | ring | 0.034 | 1 | 0 | 1.404 | 73.47 | 0.997 | 89784 | 0.294 | 0.19 |
| iPhone13,2 | Apple A14 GPU | compute | 0 | flow | ring | 0.034 | 1 | 1 | 2.776 | 77.76 | 0.999 | 67179 | 0.621 | 0.16 |
| iPhone13,2 | Apple A14 GPU | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 1.343 | 67.49 | 0.996 | 98642 | 1.530 | 65.57 |
| iPhone13,2 | Apple A14 GPU | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 2.695 | 71.57 | 0.999 | 74117 | 2.037 | 67.55 |
| iPhone13,2 | Apple A14 GPU | cpu | 6 | flow | ring | 0.034 | 1 | 0 | 1.346 | 67.04 | 0.996 | 99246 | 1.140 | 18.48 |
| iPhone13,2 | Apple A14 GPU | cpu | 6 | flow | ring | 0.034 | 1 | 1 | 2.718 | 71.03 | 0.999 | 74362 | 1.550 | 13.32 |
| iPhone13,2 | Apple A14 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.430 | 84.14 | 0.998 | 78082 | 0.234 | 0.07 |
| iPhone13,2 | Apple A14 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 2.784 | 87.88 | 0.999 | 59362 | 0.558 | 0.01 |
