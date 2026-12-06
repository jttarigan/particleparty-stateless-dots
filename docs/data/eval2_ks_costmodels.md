# Bench summary (222 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / compute / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.698 | 2.457 | 0.958 | 0.386 | 0.003 | 1.907 | 34.9 |
| 80001 | 3 | 1.391 | 1.633 | 0.009 | 0.386 | 0.003 | 2.036 | 17.4 |

fit: gpu p50 = 0.467 ms + 11.56 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1401869, for 8 ms (half budget): 651761
cpu fit: cpu p50 = 0.386 ms + -0.00 ns/dot x dots (R^2 1.000)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / compute / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 0.790 | 2.472 | 0.739 | 0.408 | 0.005 | 1.895 | 36.9 |
| 81387 | 3 | 1.681 | 1.754 | 0.007 | 0.406 | 0.005 | 2.327 | 20.7 |

fit: gpu p50 = 0.472 ms + 14.86 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1090047, for 8 ms (half budget): 506602
cpu fit: cpu p50 = 0.408 ms + -0.03 ns/dot x dots (R^2 1.000)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / compute / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.692 | 2.503 | 0.294 | 0.385 | 0.003 | 1.917 | 34.6 |
| 80001 | 3 | 1.286 | 1.645 | 0.020 | 0.386 | 0.003 | 2.007 | 16.1 |

fit: gpu p50 = 0.493 ms + 9.91 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1632623, for 8 ms (half budget): 757602
cpu fit: cpu p50 = 0.385 ms + 0.02 ns/dot x dots (R^2 1.000)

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

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.001 | 1.002 | 0.001 | 0.680 | 0.003 | 2.094 | 500.0 |
| 5001 | 3 | 1.049 | 1.050 | 0.010 | 1.460 | 0.003 | 2.935 | 209.7 |
| 10001 | 3 | 1.151 | 1.159 | 0.007 | 2.098 | 0.002 | 4.046 | 115.1 |
| 20001 | 3 | 1.552 | 1.565 | 0.010 | 2.735 | 0.002 | 5.122 | 77.6 |
| 40001 | 3 | 2.391 | 2.405 | 0.014 | 5.265 | 0.003 | 8.340 | 59.8 |
| 80001 | 3 | 4.096 | 4.116 | 0.012 | 5.393 | 0.002 | 10.497 | 51.2 |
| 102401 | 3 | 5.060 | 5.094 | 0.025 | 5.341 | 0.002 | 11.054 | 49.4 |

fit: gpu p50 = 0.802 ms + 41.18 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 385321, for 8 ms (half budget): 174783
cpu fit: cpu p50 = 1.618 ms + 44.89 ns/dot x dots (R^2 0.776)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.756 | 1.766 | 0.002 | 0.852 | 0.003 | 2.495 | 877.5 |
| 5001 | 3 | 1.818 | 1.828 | 0.002 | 1.628 | 0.003 | 3.832 | 363.6 |
| 10001 | 3 | 1.960 | 1.976 | 0.013 | 2.227 | 0.002 | 4.844 | 196.0 |
| 20001 | 3 | 2.415 | 2.437 | 0.007 | 3.085 | 0.003 | 6.126 | 120.8 |
| 40001 | 3 | 3.264 | 3.290 | 0.007 | 5.379 | 0.003 | 9.495 | 81.6 |
| 80001 | 3 | 4.956 | 4.994 | 0.017 | 4.961 | 0.002 | 10.623 | 61.9 |
| 102401 | 3 | 5.917 | 5.973 | 0.024 | 4.716 | 0.002 | 11.240 | 57.8 |

fit: gpu p50 = 1.598 ms + 42.01 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 358768, for 8 ms (half budget): 152385
cpu fit: cpu p50 = 1.916 ms + 36.38 ns/dot x dots (R^2 0.653)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x6 threads / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 2.406 | 2.554 | 0.016 | 1.563 | 0.003 | 4.480 | 120.3 |
| 80001 | 3 | 5.496 | 5.829 | 0.061 | 2.118 | 0.003 | 8.968 | 68.7 |

fit: gpu p50 = 1.376 ms + 51.49 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 297010, for 8 ms (half budget): 128634
cpu fit: cpu p50 = 1.378 ms + 9.26 ns/dot x dots (R^2 1.000)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x6 threads / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 2.791 | 3.023 | 0.071 | 1.814 | 0.005 | 5.066 | 130.5 |
| 81387 | 3 | 6.814 | 6.996 | 0.108 | 2.833 | 0.005 | 11.302 | 83.7 |

fit: gpu p50 = 1.357 ms + 67.05 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 228378, for 8 ms (half budget): 99072
cpu fit: cpu p50 = 1.451 ms + 16.98 ns/dot x dots (R^2 1.000)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x6 threads / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 2.398 | 2.428 | 0.007 | 1.644 | 0.002 | 4.646 | 119.9 |
| 80001 | 3 | 4.987 | 5.072 | 0.023 | 2.618 | 0.002 | 9.190 | 62.3 |

fit: gpu p50 = 1.535 ms + 43.16 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 350703, for 8 ms (half budget): 149807
cpu fit: cpu p50 = 1.319 ms + 16.24 ns/dot x dots (R^2 1.000)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.998 | 1.000 | 0.001 | 0.385 | 0.003 | 1.796 | 499.0 |
| 5001 | 3 | 1.047 | 1.048 | 0.001 | 0.619 | 0.003 | 2.086 | 209.4 |
| 10001 | 3 | 1.148 | 1.153 | 0.001 | 1.013 | 0.003 | 2.591 | 114.7 |
| 20001 | 3 | 1.552 | 1.562 | 0.002 | 1.367 | 0.002 | 3.534 | 77.6 |
| 40001 | 3 | 2.388 | 2.402 | 0.004 | 1.667 | 0.003 | 4.624 | 59.7 |
| 80001 | 3 | 4.113 | 4.150 | 0.003 | 1.946 | 0.002 | 7.207 | 51.4 |
| 102401 | 3 | 5.083 | 5.139 | 0.006 | 2.470 | 0.002 | 8.975 | 49.6 |

fit: gpu p50 = 0.797 ms + 41.45 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 382922, for 8 ms (half budget): 173771
cpu fit: cpu p50 = 0.699 ms + 17.63 ns/dot x dots (R^2 0.889)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.494 | 1.765 | 1.301 | 0.567 | 0.003 | 1.878 | 246.9 |
| 5001 | 3 | 1.816 | 1.822 | 0.004 | 0.804 | 0.003 | 3.031 | 363.1 |
| 10001 | 3 | 1.955 | 1.971 | 0.007 | 1.219 | 0.003 | 3.573 | 195.5 |
| 20001 | 3 | 2.424 | 2.443 | 0.003 | 1.526 | 0.003 | 4.775 | 121.2 |
| 40001 | 3 | 3.294 | 3.321 | 0.009 | 1.771 | 0.003 | 5.724 | 82.4 |
| 80001 | 3 | 5.023 | 5.075 | 0.036 | 2.013 | 0.002 | 8.348 | 62.8 |
| 102401 | 3 | 5.976 | 6.066 | 0.045 | 2.547 | 0.003 | 10.088 | 58.4 |

fit: gpu p50 = 1.239 ms + 47.45 ns/dot x dots (R^2 0.956); dots for a 16.7 ms frame alone: 325218, for 8 ms (half budget): 142490
cpu fit: cpu p50 = 0.887 ms + 16.32 ns/dot x dots (R^2 0.873)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.696 | 2.419 | 0.071 | 0.344 | 0.003 | 1.777 | 34.8 |
| 80001 | 3 | 1.339 | 1.492 | 0.047 | 0.344 | 0.003 | 1.911 | 16.7 |

fit: gpu p50 = 0.482 ms + 10.72 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1509881, for 8 ms (half budget): 701238
cpu fit: cpu p50 = 0.344 ms + 0.01 ns/dot x dots (R^2 1.000)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 0.770 | 1.980 | 0.293 | 0.344 | 0.005 | 1.799 | 36.0 |
| 81387 | 3 | 1.621 | 1.675 | 0.008 | 0.345 | 0.005 | 2.194 | 19.9 |

fit: gpu p50 = 0.467 ms + 14.18 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1142552, for 8 ms (half budget): 531200
cpu fit: cpu p50 = 0.344 ms + 0.02 ns/dot x dots (R^2 1.000)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.869 | 2.472 | 0.234 | 0.344 | 0.003 | 1.891 | 43.4 |
| 80001 | 3 | 1.302 | 1.391 | 0.004 | 0.346 | 0.003 | 1.894 | 16.3 |

fit: gpu p50 = 0.724 ms + 7.22 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 2208532, for 8 ms (half budget): 1007701
cpu fit: cpu p50 = 0.344 ms + 0.03 ns/dot x dots (R^2 1.000)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.012 | 1.014 | 0.001 | 0.148 | 0.003 | 1.561 | 506.0 |
| 5001 | 3 | 1.060 | 1.061 | 0.010 | 0.149 | 0.003 | 1.603 | 211.9 |
| 10001 | 3 | 1.159 | 1.164 | 0.001 | 0.147 | 0.003 | 1.707 | 115.9 |
| 20001 | 3 | 1.320 | 1.568 | 0.261 | 0.147 | 0.003 | 1.865 | 66.0 |
| 40001 | 3 | 1.271 | 1.302 | 0.009 | 0.150 | 0.003 | 1.681 | 31.8 |
| 80001 | 3 | 1.039 | 1.071 | 0.040 | 0.147 | 0.003 | 1.426 | 13.0 |
| 102401 | 3 | 1.279 | 1.332 | 0.002 | 0.147 | 0.003 | 1.668 | 12.5 |

fit: gpu p50 = 1.129 ms + 0.91 ns/dot x dots (R^2 0.080); dots for a 16.7 ms frame alone: 16999575, for 8 ms (half budget): 7515792
cpu fit: cpu p50 = 0.148 ms + -0.01 ns/dot x dots (R^2 0.102)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.500 | 1.772 | 1.295 | 0.339 | 0.003 | 1.806 | 749.7 |
| 5001 | 3 | 1.827 | 1.834 | 0.002 | 0.344 | 0.003 | 2.573 | 365.2 |
| 10001 | 3 | 1.960 | 1.982 | 0.043 | 0.345 | 0.003 | 2.596 | 196.0 |
| 20001 | 3 | 1.644 | 2.192 | 0.014 | 0.347 | 0.003 | 2.499 | 82.2 |
| 40001 | 3 | 1.456 | 1.776 | 0.008 | 0.347 | 0.003 | 2.164 | 36.4 |
| 80001 | 3 | 1.247 | 1.532 | 0.124 | 0.347 | 0.003 | 1.912 | 15.6 |
| 102401 | 3 | 1.466 | 1.530 | 0.042 | 0.346 | 0.003 | 2.057 | 14.3 |

fit: gpu p50 = 1.738 ms + -4.10 ns/dot x dots (R^2 0.446); dots for a 16.7 ms frame alone: n/a, for 8 ms (half budget): n/a
cpu fit: cpu p50 = 0.344 ms + 0.04 ns/dot x dots (R^2 0.322)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | assemble | ring | 0.034 | 1 | 1 | 0.467 | 11.56 | 1.000 | 651761 | 0.386 | -0.00 |
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | death | ring | 0.034 | 1 | 1 | 0.472 | 14.86 | 1.000 | 506602 | 0.408 | -0.03 |
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | flow | mandala | 0.034 | 1 | 1 | 0.493 | 9.91 | 1.000 | 757602 | 0.385 | 0.02 |
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | flow | ring | 0.034 | 1 | 0 | 1.201 | 1.05 | 0.042 | 6460907 | 0.193 | -0.06 |
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | flow | ring | 0.034 | 1 | 1 | 1.527 | 0.19 | 0.000 | 34023394 | 0.385 | -0.02 |
| iPhone18,2 | Apple A19 Pro GPU | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 0.802 | 41.18 | 0.998 | 174783 | 1.618 | 44.89 |
| iPhone18,2 | Apple A19 Pro GPU | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 1.598 | 42.01 | 0.999 | 152385 | 1.916 | 36.38 |
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | assemble | ring | 0.034 | 1 | 1 | 1.376 | 51.49 | 1.000 | 128634 | 1.378 | 9.26 |
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | death | ring | 0.034 | 1 | 1 | 1.357 | 67.05 | 1.000 | 99072 | 1.451 | 16.98 |
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | flow | mandala | 0.034 | 1 | 1 | 1.535 | 43.16 | 1.000 | 149807 | 1.319 | 16.24 |
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | flow | ring | 0.034 | 1 | 0 | 0.797 | 41.45 | 0.998 | 173771 | 0.699 | 17.63 |
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | flow | ring | 0.034 | 1 | 1 | 1.239 | 47.45 | 0.956 | 142490 | 0.887 | 16.32 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | assemble | ring | 0.034 | 1 | 1 | 0.482 | 10.72 | 1.000 | 701238 | 0.344 | 0.01 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | death | ring | 0.034 | 1 | 1 | 0.467 | 14.18 | 1.000 | 531200 | 0.344 | 0.02 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | mandala | 0.034 | 1 | 1 | 0.724 | 7.22 | 1.000 | 1007701 | 0.344 | 0.03 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.129 | 0.91 | 0.080 | 7515792 | 0.148 | -0.01 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 1.738 | -4.10 | 0.446 | n/a | 0.344 | 0.04 |
