# Bench summary (224 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x1001 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 1.841 | 2.009 | 0.236 | 0.376 | 0.036 | 2.560 | 46.0 |

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.737 | 0.739 | 0.002 | 0.149 | 0.003 | 1.285 | 368.1 |
| 5001 | 3 | 0.786 | 0.787 | 0.001 | 0.149 | 0.003 | 1.336 | 157.1 |
| 10001 | 3 | 0.931 | 0.934 | 0.001 | 0.152 | 0.003 | 1.470 | 93.1 |
| 20001 | 3 | 1.226 | 1.232 | 0.001 | 0.151 | 0.003 | 1.785 | 61.3 |
| 40001 | 3 | 1.268 | 1.774 | 0.015 | 0.152 | 0.003 | 1.750 | 31.7 |
| 80001 | 3 | 1.012 | 1.090 | 0.172 | 0.150 | 0.003 | 1.429 | 12.6 |

fit: gpu p50 = 0.905 ms + 3.38 ns/dot x dots (R^2 0.208); dots for a 16.7 ms frame alone: 4657493, for 8 ms (half budget): 2096127
cpu fit: cpu p50 = 0.150 ms + 0.00 ns/dot x dots (R^2 0.000)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.475 | 1.005 | 0.576 | 0.333 | 0.003 | 1.254 | 237.4 |
| 5001 | 3 | 1.058 | 1.065 | 0.001 | 0.344 | 0.003 | 1.810 | 211.6 |
| 10001 | 3 | 1.212 | 1.219 | 0.002 | 0.344 | 0.003 | 1.964 | 121.2 |
| 20001 | 3 | 1.517 | 1.525 | 0.001 | 0.344 | 0.003 | 2.268 | 75.8 |
| 40001 | 3 | 1.738 | 2.139 | 0.631 | 0.348 | 0.003 | 2.500 | 43.5 |
| 80001 | 3 | 1.630 | 1.842 | 0.171 | 0.347 | 0.003 | 2.296 | 20.4 |

fit: gpu p50 = 0.982 ms + 11.08 ns/dot x dots (R^2 0.498); dots for a 16.7 ms frame alone: 1416460, for 8 ms (half budget): 633659
cpu fit: cpu p50 = 0.340 ms + 0.12 ns/dot x dots (R^2 0.400)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.013 | 1.014 | 0.011 | 0.151 | 0.003 | 1.569 | 506.1 |
| 5001 | 3 | 1.061 | 1.062 | 0.002 | 0.150 | 0.003 | 1.619 | 212.1 |
| 10001 | 3 | 1.141 | 1.143 | 0.001 | 0.150 | 0.003 | 1.691 | 114.1 |
| 20001 | 3 | 1.461 | 1.468 | 0.002 | 0.153 | 0.003 | 2.022 | 73.0 |
| 40001 | 3 | 1.199 | 1.509 | 0.046 | 0.152 | 0.003 | 1.796 | 30.0 |
| 80001 | 3 | 0.954 | 0.968 | 0.085 | 0.147 | 0.003 | 1.325 | 11.9 |

fit: gpu p50 = 1.176 ms + -1.46 ns/dot x dots (R^2 0.057); dots for a 16.7 ms frame alone: n/a, for 8 ms (half budget): n/a
cpu fit: cpu p50 = 0.152 ms + -0.04 ns/dot x dots (R^2 0.362)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.768 | 1.772 | 0.026 | 0.344 | 0.003 | 2.510 | 883.5 |
| 5001 | 3 | 1.822 | 1.827 | 0.001 | 0.343 | 0.003 | 2.569 | 364.3 |
| 10001 | 3 | 1.911 | 1.921 | 0.022 | 0.345 | 0.003 | 2.497 | 191.1 |
| 20001 | 3 | 1.578 | 2.290 | 0.729 | 0.347 | 0.003 | 2.533 | 78.9 |
| 40001 | 3 | 1.507 | 1.657 | 0.603 | 0.345 | 0.003 | 2.123 | 37.7 |
| 80001 | 3 | 1.510 | 1.625 | 0.049 | 0.347 | 0.003 | 2.119 | 18.9 |

fit: gpu p50 = 1.800 ms + -4.48 ns/dot x dots (R^2 0.588); dots for a 16.7 ms frame alone: n/a, for 8 ms (half budget): n/a
cpu fit: cpu p50 = 0.344 ms + 0.03 ns/dot x dots (R^2 0.293)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.737 | 0.739 | 0.003 | 0.148 | 0.003 | 1.287 | 368.2 |
| 5001 | 3 | 0.801 | 0.804 | 0.001 | 0.149 | 0.003 | 1.345 | 160.2 |
| 10001 | 3 | 0.955 | 0.959 | 0.001 | 0.152 | 0.003 | 1.524 | 95.5 |
| 20001 | 3 | 1.271 | 1.279 | 0.002 | 0.151 | 0.003 | 1.832 | 63.5 |
| 40001 | 3 | 1.329 | 1.341 | 0.251 | 0.153 | 0.003 | 1.772 | 33.2 |
| 80001 | 3 | 1.046 | 1.265 | 0.102 | 0.148 | 0.003 | 1.448 | 13.1 |

fit: gpu p50 = 0.924 ms + 3.77 ns/dot x dots (R^2 0.216); dots for a 16.7 ms frame alone: 4172989, for 8 ms (half budget): 1875206
cpu fit: cpu p50 = 0.150 ms + -0.00 ns/dot x dots (R^2 0.001)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.001 | 1.007 | 0.007 | 0.345 | 0.003 | 1.740 | 500.4 |
| 5001 | 3 | 1.075 | 1.082 | 0.001 | 0.346 | 0.003 | 1.830 | 215.1 |
| 10001 | 3 | 1.241 | 1.250 | 0.004 | 0.347 | 0.003 | 1.982 | 124.1 |
| 20001 | 3 | 1.568 | 1.579 | 0.003 | 0.344 | 0.003 | 2.321 | 78.4 |
| 40001 | 3 | 1.567 | 2.257 | 0.012 | 0.347 | 0.003 | 2.507 | 39.2 |
| 80001 | 3 | 1.574 | 1.808 | 0.022 | 0.348 | 0.003 | 2.261 | 19.7 |

fit: gpu p50 = 1.162 ms + 6.72 ns/dot x dots (R^2 0.566); dots for a 16.7 ms frame alone: 2308779, for 8 ms (half budget): 1018013
cpu fit: cpu p50 = 0.345 ms + 0.03 ns/dot x dots (R^2 0.467)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.013 | 1.014 | 0.002 | 0.148 | 0.003 | 1.567 | 506.2 |
| 5001 | 3 | 1.061 | 1.062 | 0.002 | 0.150 | 0.003 | 1.614 | 212.2 |
| 10001 | 3 | 1.161 | 1.166 | 0.000 | 0.149 | 0.003 | 1.720 | 116.1 |
| 20001 | 3 | 1.412 | 1.572 | 0.213 | 0.151 | 0.003 | 1.899 | 70.6 |
| 40001 | 3 | 1.282 | 1.306 | 0.083 | 0.152 | 0.003 | 1.692 | 32.0 |
| 80001 | 3 | 1.043 | 1.106 | 0.008 | 0.148 | 0.003 | 1.438 | 13.0 |

fit: gpu p50 = 1.165 ms + -0.12 ns/dot x dots (R^2 0.001); dots for a 16.7 ms frame alone: n/a, for 8 ms (half budget): n/a
cpu fit: cpu p50 = 0.150 ms + -0.01 ns/dot x dots (R^2 0.026)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.769 | 1.773 | 0.001 | 0.346 | 0.003 | 2.515 | 883.9 |
| 5001 | 3 | 1.827 | 1.833 | 0.002 | 0.346 | 0.003 | 2.577 | 365.4 |
| 10001 | 3 | 1.978 | 1.989 | 0.002 | 0.348 | 0.003 | 2.723 | 197.7 |
| 20001 | 3 | 1.641 | 2.345 | 0.015 | 0.348 | 0.003 | 2.477 | 82.1 |
| 40001 | 5 | 1.479 | 1.782 | 0.184 | 0.347 | 0.003 | 2.201 | 37.0 |
| 80001 | 3 | 1.570 | 1.645 | 0.288 | 0.346 | 0.003 | 2.078 | 19.6 |

fit: gpu p50 = 1.820 ms + -4.19 ns/dot x dots (R^2 0.468); dots for a 16.7 ms frame alone: n/a, for 8 ms (half budget): n/a
cpu fit: cpu p50 = 0.347 ms + 0.00 ns/dot x dots (R^2 0.005)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.737 | 0.740 | 0.002 | 0.149 | 0.003 | 1.289 | 368.4 |
| 5001 | 3 | 0.823 | 0.826 | 0.001 | 0.150 | 0.003 | 1.374 | 164.6 |
| 10001 | 3 | 0.998 | 1.002 | 0.001 | 0.149 | 0.003 | 1.552 | 99.8 |
| 20001 | 3 | 1.358 | 1.368 | 0.001 | 0.152 | 0.003 | 1.919 | 67.9 |
| 40001 | 3 | 1.172 | 1.456 | 0.022 | 0.153 | 0.003 | 1.757 | 29.3 |
| 80001 | 3 | 0.942 | 1.011 | 0.041 | 0.150 | 0.003 | 1.337 | 11.8 |

fit: gpu p50 = 0.963 ms + 1.62 ns/dot x dots (R^2 0.044); dots for a 16.7 ms frame alone: 9690737, for 8 ms (half budget): 4341748
cpu fit: cpu p50 = 0.150 ms + 0.01 ns/dot x dots (R^2 0.061)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.004 | 1.010 | 0.000 | 0.344 | 0.003 | 1.758 | 501.9 |
| 5001 | 3 | 1.100 | 1.108 | 0.001 | 0.346 | 0.003 | 1.853 | 220.0 |
| 10001 | 3 | 1.296 | 1.305 | 0.002 | 0.346 | 0.003 | 2.049 | 129.6 |
| 20001 | 3 | 1.659 | 1.672 | 0.001 | 0.345 | 0.003 | 2.407 | 82.9 |
| 40001 | 3 | 1.663 | 2.214 | 0.007 | 0.348 | 0.003 | 2.524 | 41.6 |
| 80001 | 3 | 1.571 | 1.736 | 0.044 | 0.346 | 0.003 | 2.238 | 19.6 |

fit: gpu p50 = 1.212 ms + 6.52 ns/dot x dots (R^2 0.447); dots for a 16.7 ms frame alone: 2369909, for 8 ms (half budget): 1040710
cpu fit: cpu p50 = 0.345 ms + 0.02 ns/dot x dots (R^2 0.224)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.013 | 1.015 | 0.003 | 0.150 | 0.003 | 1.568 | 506.4 |
| 5001 | 3 | 1.062 | 1.064 | 0.002 | 0.152 | 0.003 | 1.625 | 212.5 |
| 10001 | 3 | 1.285 | 1.291 | 0.001 | 0.152 | 0.003 | 1.845 | 128.5 |
| 20001 | 3 | 1.286 | 1.290 | 0.000 | 0.153 | 0.003 | 1.799 | 64.3 |
| 40001 | 3 | 1.060 | 1.065 | 0.321 | 0.148 | 0.003 | 1.413 | 26.5 |
| 80001 | 3 | 1.351 | 1.359 | 0.002 | 0.149 | 0.003 | 1.730 | 16.9 |

fit: gpu p50 = 1.107 ms + 2.65 ns/dot x dots (R^2 0.289); dots for a 16.7 ms frame alone: 5880565, for 8 ms (half budget): 2604516
cpu fit: cpu p50 = 0.152 ms + -0.04 ns/dot x dots (R^2 0.334)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.770 | 1.776 | 0.013 | 0.344 | 0.003 | 2.516 | 884.5 |
| 5001 | 3 | 1.875 | 1.884 | 0.000 | 0.346 | 0.003 | 2.600 | 375.0 |
| 10001 | 3 | 2.074 | 2.161 | 0.709 | 0.347 | 0.003 | 2.719 | 207.3 |
| 20001 | 3 | 1.481 | 1.858 | 0.103 | 0.349 | 0.003 | 2.212 | 74.1 |
| 40001 | 3 | 1.542 | 1.726 | 0.196 | 0.346 | 0.003 | 2.041 | 38.5 |
| 80001 | 3 | 1.527 | 1.537 | 0.001 | 0.345 | 0.003 | 2.102 | 19.1 |

fit: gpu p50 = 1.839 ms + -4.88 ns/dot x dots (R^2 0.381); dots for a 16.7 ms frame alone: n/a, for 8 ms (half budget): n/a
cpu fit: cpu p50 = 0.347 ms + -0.01 ns/dot x dots (R^2 0.057)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x401 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 1.708 | 1.771 | 0.072 | 0.356 | 0.010 | 2.314 | 42.7 |

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x41 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 1.246 | 1.807 | 0.385 | 0.341 | 0.002 | 1.825 | 31.1 |

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.02 | 0.5 | 0 | 0.905 | 3.38 | 0.208 | 2096127 | 0.150 | 0.00 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.02 | 0.5 | 1 | 0.982 | 11.08 | 0.498 | 633659 | 0.340 | 0.12 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.02 | 1 | 0 | 1.176 | -1.46 | 0.057 | n/a | 0.152 | -0.04 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.02 | 1 | 1 | 1.800 | -4.48 | 0.588 | n/a | 0.344 | 0.03 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.034 | 0.5 | 0 | 0.924 | 3.77 | 0.216 | 1875206 | 0.150 | -0.00 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.034 | 0.5 | 1 | 1.162 | 6.72 | 0.566 | 1018013 | 0.345 | 0.03 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.165 | -0.12 | 0.001 | n/a | 0.150 | -0.01 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 1.820 | -4.19 | 0.468 | n/a | 0.347 | 0.00 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.06 | 0.5 | 0 | 0.963 | 1.62 | 0.044 | 4341748 | 0.150 | 0.01 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.06 | 0.5 | 1 | 1.212 | 6.52 | 0.447 | 1040710 | 0.345 | 0.02 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.06 | 1 | 0 | 1.107 | 2.65 | 0.289 | 2604516 | 0.152 | -0.04 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.06 | 1 | 1 | 1.839 | -4.88 | 0.381 | n/a | 0.347 | -0.01 |
