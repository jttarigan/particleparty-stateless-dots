# Bench summary (264 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x1001 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 3 | 0.656 | 0.668 | 0.015 | 0.061 | 0.012 | 0.943 | 16.4 |

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.105 | 0.114 | 0.002 | 0.018 | 0.001 | 0.302 | 52.7 |
| 5001 | 3 | 0.114 | 0.115 | 0.001 | 0.018 | 0.001 | 0.300 | 22.9 |
| 10001 | 3 | 0.136 | 0.138 | 0.002 | 0.018 | 0.001 | 0.322 | 13.6 |
| 20001 | 3 | 0.184 | 0.189 | 0.018 | 0.018 | 0.001 | 0.365 | 9.2 |
| 40001 | 3 | 0.291 | 0.296 | 0.020 | 0.018 | 0.001 | 0.481 | 7.3 |
| 80001 | 3 | 0.513 | 0.520 | 0.036 | 0.047 | 0.001 | 0.760 | 6.4 |
| 102401 | 3 | 0.634 | 0.641 | 0.059 | 0.047 | 0.001 | 0.875 | 6.2 |

fit: gpu p50 = 0.085 ms + 5.33 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 3111368, for 8 ms (half budget): 1484858
cpu fit: cpu p50 = 0.014 ms + 0.33 ns/dot x dots (R^2 0.871)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.150 | 0.641 | 0.014 | 0.042 | 0.001 | 0.558 | 75.0 |
| 5001 | 3 | 0.158 | 0.159 | 0.001 | 0.040 | 0.001 | 0.364 | 31.5 |
| 10001 | 3 | 0.183 | 0.201 | 0.006 | 0.040 | 0.001 | 0.391 | 18.3 |
| 20001 | 3 | 0.235 | 0.239 | 0.021 | 0.040 | 0.001 | 0.451 | 11.8 |
| 40001 | 3 | 0.343 | 0.346 | 0.033 | 0.040 | 0.001 | 0.560 | 8.6 |
| 80001 | 3 | 0.567 | 0.573 | 0.052 | 0.067 | 0.001 | 0.840 | 7.1 |
| 102401 | 3 | 0.686 | 0.693 | 0.065 | 0.067 | 0.001 | 0.961 | 6.7 |

fit: gpu p50 = 0.131 ms + 5.42 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 3053255, for 8 ms (half budget): 1452681
cpu fit: cpu p50 = 0.037 ms + 0.30 ns/dot x dots (R^2 0.853)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.147 | 0.151 | 0.006 | 0.018 | 0.001 | 0.335 | 73.3 |
| 5001 | 3 | 0.155 | 0.160 | 0.004 | 0.018 | 0.001 | 0.341 | 31.0 |
| 10001 | 3 | 0.169 | 0.173 | 0.006 | 0.018 | 0.001 | 0.358 | 16.9 |
| 20001 | 3 | 0.228 | 0.251 | 0.020 | 0.018 | 0.001 | 0.454 | 11.4 |
| 40001 | 3 | 0.386 | 0.390 | 0.027 | 0.018 | 0.001 | 0.594 | 9.6 |
| 80001 | 3 | 0.670 | 0.676 | 0.056 | 0.047 | 0.001 | 0.924 | 8.4 |
| 102401 | 3 | 0.811 | 0.830 | 0.070 | 0.047 | 0.001 | 1.064 | 7.9 |

fit: gpu p50 = 0.113 ms + 6.84 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 2419340, for 8 ms (half budget): 1152469
cpu fit: cpu p50 = 0.014 ms + 0.33 ns/dot x dots (R^2 0.873)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.02 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.260 | 0.266 | 0.008 | 0.040 | 0.001 | 0.478 | 129.8 |
| 5001 | 3 | 0.273 | 0.279 | 0.005 | 0.040 | 0.001 | 0.489 | 54.6 |
| 10001 | 3 | 0.303 | 0.309 | 0.010 | 0.040 | 0.001 | 0.513 | 30.3 |
| 20001 | 3 | 0.373 | 0.387 | 0.054 | 0.040 | 0.001 | 0.588 | 18.7 |
| 40001 | 3 | 0.539 | 0.552 | 0.045 | 0.067 | 0.001 | 0.821 | 13.5 |
| 80001 | 3 | 0.849 | 0.864 | 0.066 | 0.069 | 0.001 | 1.133 | 10.6 |
| 102401 | 3 | 0.999 | 1.045 | 0.082 | 0.069 | 0.001 | 1.277 | 9.8 |

fit: gpu p50 = 0.234 ms + 7.54 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2179024, for 8 ms (half budget): 1029571
cpu fit: cpu p50 = 0.039 ms + 0.35 ns/dot x dots (R^2 0.807)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.105 | 0.106 | 0.000 | 0.018 | 0.001 | 0.291 | 52.7 |
| 5001 | 3 | 0.117 | 0.118 | 0.001 | 0.018 | 0.001 | 0.304 | 23.3 |
| 10001 | 3 | 0.140 | 0.144 | 0.003 | 0.018 | 0.001 | 0.326 | 14.0 |
| 20001 | 3 | 0.191 | 0.196 | 0.018 | 0.018 | 0.001 | 0.374 | 9.6 |
| 40001 | 3 | 0.301 | 0.307 | 0.026 | 0.018 | 0.001 | 0.494 | 7.5 |
| 80001 | 3 | 0.533 | 0.540 | 0.046 | 0.047 | 0.001 | 0.781 | 6.7 |
| 102401 | 3 | 0.661 | 0.668 | 0.059 | 0.047 | 0.001 | 0.905 | 6.5 |

fit: gpu p50 = 0.086 ms + 5.58 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2971835, for 8 ms (half budget): 1418188
cpu fit: cpu p50 = 0.014 ms + 0.33 ns/dot x dots (R^2 0.876)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.147 | 0.185 | 0.496 | 0.040 | 0.001 | 0.374 | 73.4 |
| 5001 | 3 | 0.163 | 0.164 | 0.000 | 0.040 | 0.001 | 0.378 | 32.6 |
| 10001 | 3 | 0.190 | 0.197 | 0.006 | 0.040 | 0.001 | 0.402 | 19.0 |
| 20001 | 3 | 0.242 | 0.245 | 0.028 | 0.040 | 0.001 | 0.456 | 12.1 |
| 40001 | 3 | 0.356 | 0.359 | 0.032 | 0.040 | 0.001 | 0.569 | 8.9 |
| 80001 | 3 | 0.589 | 0.597 | 0.057 | 0.067 | 0.001 | 0.862 | 7.4 |
| 102401 | 3 | 0.716 | 0.784 | 0.067 | 0.066 | 0.001 | 0.998 | 7.0 |

fit: gpu p50 = 0.132 ms + 5.69 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 2905398, for 8 ms (half budget): 1382227
cpu fit: cpu p50 = 0.036 ms + 0.31 ns/dot x dots (R^2 0.871)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.147 | 0.152 | 0.005 | 0.018 | 0.001 | 0.337 | 73.5 |
| 5001 | 3 | 0.156 | 0.160 | 0.004 | 0.018 | 0.001 | 0.343 | 31.1 |
| 10001 | 3 | 0.181 | 0.184 | 0.005 | 0.018 | 0.001 | 0.366 | 18.1 |
| 20001 | 3 | 0.251 | 0.260 | 0.023 | 0.018 | 0.001 | 0.435 | 12.6 |
| 40001 | 3 | 0.423 | 0.434 | 0.032 | 0.047 | 0.001 | 0.677 | 10.6 |
| 80001 | 3 | 0.752 | 0.759 | 0.070 | 0.047 | 0.001 | 0.996 | 9.4 |
| 102401 | 3 | 0.911 | 0.921 | 0.088 | 0.048 | 0.001 | 1.166 | 8.9 |

fit: gpu p50 = 0.112 ms + 7.84 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 2110690, for 8 ms (half budget): 1005475
cpu fit: cpu p50 = 0.018 ms + 0.34 ns/dot x dots (R^2 0.774)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.261 | 0.267 | 0.005 | 0.040 | 0.001 | 0.474 | 130.4 |
| 5001 | 3 | 0.284 | 0.295 | 0.002 | 0.040 | 0.001 | 0.496 | 56.7 |
| 10001 | 3 | 0.325 | 0.332 | 0.007 | 0.040 | 0.001 | 0.543 | 32.5 |
| 20001 | 3 | 0.418 | 0.424 | 0.072 | 0.040 | 0.001 | 0.669 | 20.9 |
| 40001 | 6 | 0.596 | 0.608 | 0.048 | 0.067 | 0.001 | 0.869 | 14.9 |
| 80001 | 3 | 0.926 | 0.936 | 0.080 | 0.069 | 0.001 | 1.210 | 11.6 |
| 102401 | 3 | 1.090 | 1.099 | 0.111 | 0.070 | 0.001 | 1.367 | 10.6 |

fit: gpu p50 = 0.247 ms + 8.36 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 1965061, for 8 ms (half budget): 927639
cpu fit: cpu p50 = 0.039 ms + 0.35 ns/dot x dots (R^2 0.808)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 0.5 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.106 | 0.107 | 0.000 | 0.018 | 0.001 | 0.290 | 52.8 |
| 5001 | 3 | 0.120 | 0.123 | 0.001 | 0.018 | 0.001 | 0.305 | 24.0 |
| 10001 | 3 | 0.146 | 0.150 | 0.005 | 0.018 | 0.001 | 0.333 | 14.6 |
| 20001 | 3 | 0.204 | 0.209 | 0.018 | 0.018 | 0.001 | 0.388 | 10.2 |
| 40001 | 3 | 0.331 | 0.342 | 0.029 | 0.018 | 0.001 | 0.520 | 8.3 |
| 80001 | 3 | 0.601 | 0.614 | 0.061 | 0.047 | 0.001 | 0.843 | 7.5 |
| 102401 | 3 | 0.754 | 0.764 | 0.079 | 0.047 | 0.001 | 0.995 | 7.4 |

fit: gpu p50 = 0.082 ms + 6.50 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2553134, for 8 ms (half budget): 1218660
cpu fit: cpu p50 = 0.014 ms + 0.33 ns/dot x dots (R^2 0.874)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 0.5 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.150 | 0.172 | 0.001 | 0.040 | 0.001 | 0.381 | 75.0 |
| 5001 | 3 | 0.171 | 0.172 | 0.545 | 0.040 | 0.001 | 0.390 | 34.2 |
| 10001 | 3 | 0.200 | 0.201 | 0.003 | 0.040 | 0.001 | 0.416 | 20.0 |
| 20001 | 3 | 0.255 | 0.263 | 0.023 | 0.040 | 0.001 | 0.471 | 12.7 |
| 40001 | 3 | 0.385 | 0.401 | 0.040 | 0.040 | 0.001 | 0.611 | 9.6 |
| 80001 | 3 | 0.658 | 0.671 | 0.070 | 0.067 | 0.001 | 0.934 | 8.2 |
| 102401 | 3 | 0.805 | 0.815 | 0.089 | 0.067 | 0.001 | 1.074 | 7.9 |

fit: gpu p50 = 0.133 ms + 6.54 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2527198, for 8 ms (half budget): 1202280
cpu fit: cpu p50 = 0.036 ms + 0.31 ns/dot x dots (R^2 0.876)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.148 | 0.153 | 0.003 | 0.018 | 0.001 | 0.334 | 74.0 |
| 5001 | 3 | 0.165 | 0.167 | 0.006 | 0.018 | 0.001 | 0.350 | 32.9 |
| 10001 | 3 | 0.211 | 0.215 | 0.016 | 0.018 | 0.001 | 0.393 | 21.1 |
| 20001 | 3 | 0.315 | 0.318 | 0.032 | 0.018 | 0.001 | 0.521 | 15.7 |
| 40001 | 3 | 0.531 | 0.538 | 0.067 | 0.047 | 0.001 | 0.790 | 13.3 |
| 80001 | 3 | 0.963 | 0.986 | 0.134 | 0.047 | 0.001 | 1.227 | 12.0 |
| 102401 | 3 | 1.221 | 1.234 | 0.180 | 0.048 | 0.001 | 1.471 | 11.9 |

fit: gpu p50 = 0.109 ms + 10.76 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 1539524, for 8 ms (half budget): 733558
cpu fit: cpu p50 = 0.018 ms + 0.34 ns/dot x dots (R^2 0.773)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.06 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.270 | 0.278 | 0.007 | 0.040 | 0.001 | 0.484 | 135.1 |
| 5001 | 3 | 0.309 | 0.316 | 0.008 | 0.040 | 0.001 | 0.515 | 61.7 |
| 10001 | 3 | 0.379 | 0.384 | 0.047 | 0.040 | 0.001 | 0.592 | 37.9 |
| 20001 | 3 | 0.489 | 0.494 | 0.062 | 0.067 | 0.001 | 0.773 | 24.5 |
| 40001 | 3 | 0.706 | 0.711 | 0.095 | 0.067 | 0.001 | 0.988 | 17.7 |
| 80001 | 3 | 1.145 | 1.167 | 0.175 | 0.069 | 0.001 | 1.424 | 14.3 |
| 102401 | 3 | 1.399 | 1.415 | 0.204 | 0.069 | 0.001 | 1.665 | 13.7 |

fit: gpu p50 = 0.258 ms + 11.14 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1473377, for 8 ms (half budget): 695011
cpu fit: cpu p50 = 0.045 ms + 0.30 ns/dot x dots (R^2 0.607)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x401 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 3 | 0.632 | 0.658 | 0.009 | 0.066 | 0.004 | 0.907 | 15.8 |

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x41 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 3 | 0.577 | 0.590 | 0.034 | 0.068 | 0.001 | 0.851 | 14.4 |

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.02 | 0.5 | 0 | 0.085 | 5.33 | 0.999 | 1484858 | 0.014 | 0.33 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.02 | 0.5 | 1 | 0.131 | 5.42 | 1.000 | 1452681 | 0.037 | 0.30 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.02 | 1 | 0 | 0.113 | 6.84 | 0.997 | 1152469 | 0.014 | 0.33 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.02 | 1 | 1 | 0.234 | 7.54 | 0.999 | 1029571 | 0.039 | 0.35 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 0.5 | 0 | 0.086 | 5.58 | 0.999 | 1418188 | 0.014 | 0.33 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 0.5 | 1 | 0.132 | 5.69 | 1.000 | 1382227 | 0.036 | 0.31 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 0.112 | 7.84 | 0.998 | 1005475 | 0.018 | 0.34 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.247 | 8.36 | 0.999 | 927639 | 0.039 | 0.35 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.06 | 0.5 | 0 | 0.082 | 6.50 | 0.999 | 1218660 | 0.014 | 0.33 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.06 | 0.5 | 1 | 0.133 | 6.54 | 0.999 | 1202280 | 0.036 | 0.31 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.06 | 1 | 0 | 0.109 | 10.76 | 0.999 | 733558 | 0.018 | 0.34 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.06 | 1 | 1 | 0.258 | 11.14 | 1.000 | 695011 | 0.045 | 0.30 |
