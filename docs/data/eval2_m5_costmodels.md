# Bench summary (222 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / compute / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.421 | 0.636 | 0.002 | 0.046 | 0.001 | 0.697 | 21.0 |
| 80001 | 3 | 0.966 | 1.193 | 0.001 | 0.073 | 0.001 | 1.292 | 12.1 |

fit: gpu p50 = 0.239 ms + 9.09 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1807602, for 8 ms (half budget): 853807
cpu fit: cpu p50 = 0.037 ms + 0.45 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / compute / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 0.567 | 0.685 | 0.002 | 0.070 | 0.002 | 0.845 | 26.5 |
| 81387 | 3 | 1.331 | 1.453 | 0.005 | 0.074 | 0.002 | 1.603 | 16.4 |

fit: gpu p50 = 0.295 ms + 12.73 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1286020, for 8 ms (half budget): 605130
cpu fit: cpu p50 = 0.069 ms + 0.06 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / compute / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.429 | 0.642 | 0.001 | 0.057 | 0.001 | 0.715 | 21.5 |
| 80001 | 3 | 0.987 | 1.182 | 0.001 | 0.073 | 0.001 | 1.284 | 12.3 |

fit: gpu p50 = 0.244 ms + 9.29 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1768171, for 8 ms (half budget): 834909
cpu fit: cpu p50 = 0.052 ms + 0.27 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.151 | 0.333 | 0.002 | 0.024 | 0.001 | 0.364 | 75.3 |
| 5001 | 3 | 0.161 | 0.355 | 0.002 | 0.024 | 0.001 | 0.373 | 32.2 |
| 10001 | 3 | 0.188 | 0.395 | 0.002 | 0.024 | 0.001 | 0.406 | 18.8 |
| 20001 | 3 | 0.264 | 0.461 | 0.002 | 0.023 | 0.001 | 0.486 | 13.2 |
| 40001 | 3 | 0.442 | 0.667 | 0.001 | 0.049 | 0.001 | 0.716 | 11.1 |
| 80001 | 3 | 0.790 | 1.004 | 0.001 | 0.049 | 0.001 | 1.065 | 9.9 |
| 102401 | 3 | 0.963 | 1.176 | 0.000 | 0.050 | 0.001 | 1.245 | 9.4 |

fit: gpu p50 = 0.115 ms + 8.30 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 1993714, for 8 ms (half budget): 949590
cpu fit: cpu p50 = 0.023 ms + 0.31 ns/dot x dots (R^2 0.775)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.265 | 0.490 | 0.003 | 0.045 | 0.001 | 0.513 | 132.5 |
| 5001 | 3 | 0.288 | 0.516 | 0.001 | 0.045 | 0.001 | 0.534 | 57.7 |
| 10001 | 3 | 0.337 | 0.558 | 0.007 | 0.045 | 0.001 | 0.588 | 33.7 |
| 20001 | 3 | 0.428 | 0.640 | 0.004 | 0.049 | 0.001 | 0.715 | 21.4 |
| 40001 | 3 | 0.615 | 0.835 | 0.005 | 0.071 | 0.001 | 0.911 | 15.4 |
| 80001 | 3 | 0.966 | 1.170 | 0.005 | 0.072 | 0.001 | 1.271 | 12.1 |
| 102401 | 3 | 1.142 | 1.344 | 0.007 | 0.072 | 0.001 | 1.446 | 11.1 |

fit: gpu p50 = 0.251 ms + 8.82 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 1861836, for 8 ms (half budget): 878725
cpu fit: cpu p50 = 0.046 ms + 0.31 ns/dot x dots (R^2 0.796)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.146 | 0.306 | 0.004 | 0.090 | 0.001 | 0.405 | 73.2 |
| 5001 | 3 | 0.153 | 0.369 | 0.003 | 0.219 | 0.001 | 0.545 | 30.7 |
| 10001 | 3 | 0.177 | 0.305 | 0.002 | 0.439 | 0.001 | 0.788 | 17.7 |
| 20001 | 3 | 0.247 | 0.469 | 0.001 | 0.877 | 0.001 | 1.323 | 12.4 |
| 40001 | 3 | 0.633 | 0.983 | 0.013 | 1.770 | 0.001 | 2.732 | 15.8 |
| 80001 | 3 | 0.972 | 3.652 | 0.004 | 3.518 | 0.002 | 5.188 | 12.1 |
| 102401 | 3 | 1.319 | 4.214 | 0.013 | 4.490 | 0.002 | 6.503 | 12.9 |

fit: gpu p50 = 0.085 ms + 11.78 ns/dot x dots (R^2 0.987); dots for a 16.7 ms frame alone: 1408120, for 8 ms (half budget): 672015
cpu fit: cpu p50 = 0.003 ms + 43.89 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.261 | 0.482 | 0.005 | 0.113 | 0.001 | 0.560 | 130.3 |
| 5001 | 3 | 0.282 | 0.503 | 0.001 | 0.241 | 0.001 | 0.718 | 56.4 |
| 10001 | 3 | 0.319 | 0.541 | 0.001 | 0.464 | 0.001 | 1.003 | 31.9 |
| 20001 | 3 | 0.404 | 0.540 | 0.002 | 0.907 | 0.001 | 1.517 | 20.2 |
| 40001 | 3 | 0.849 | 1.114 | 0.006 | 1.795 | 0.001 | 3.029 | 21.2 |
| 80001 | 3 | 1.143 | 3.458 | 0.006 | 3.537 | 0.002 | 5.247 | 14.3 |
| 102401 | 3 | 1.329 | 4.095 | 0.028 | 4.513 | 0.002 | 6.559 | 13.0 |

fit: gpu p50 = 0.242 ms + 11.14 ns/dot x dots (R^2 0.972); dots for a 16.7 ms frame alone: 1474422, for 8 ms (half budget): 696262
cpu fit: cpu p50 = 0.028 ms + 43.86 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.400 | 0.634 | 0.002 | 0.254 | 0.001 | 0.863 | 20.0 |
| 80001 | 3 | 0.907 | 1.129 | 0.002 | 0.692 | 0.001 | 1.868 | 11.3 |

fit: gpu p50 = 0.231 ms + 8.44 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1947309, for 8 ms (half budget): 920261
cpu fit: cpu p50 = 0.108 ms + 7.29 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 0.547 | 0.753 | 0.002 | 0.361 | 0.003 | 1.121 | 25.6 |
| 81387 | 3 | 1.276 | 1.461 | 0.001 | 0.868 | 0.003 | 2.396 | 15.7 |

fit: gpu p50 = 0.286 ms + 12.16 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1346779, for 8 ms (half budget): 634079
cpu fit: cpu p50 = 0.181 ms + 8.44 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.403 | 0.533 | 0.002 | 0.292 | 0.001 | 0.877 | 20.2 |
| 80001 | 3 | 0.917 | 1.119 | 0.003 | 0.863 | 0.001 | 2.031 | 11.5 |

fit: gpu p50 = 0.232 ms + 8.56 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1919207, for 8 ms (half budget): 906947
cpu fit: cpu p50 = 0.102 ms + 9.51 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.146 | 0.333 | 0.002 | 0.057 | 0.000 | 0.366 | 73.0 |
| 5001 | 3 | 0.155 | 0.372 | 0.001 | 0.099 | 0.000 | 0.420 | 31.0 |
| 10001 | 3 | 0.186 | 0.401 | 0.008 | 0.157 | 0.000 | 0.505 | 18.6 |
| 20001 | 3 | 0.249 | 0.473 | 0.008 | 0.231 | 0.001 | 0.663 | 12.5 |
| 40001 | 3 | 0.412 | 0.611 | 0.015 | 0.410 | 0.001 | 1.021 | 10.3 |
| 80001 | 3 | 0.726 | 0.944 | 0.032 | 0.654 | 0.001 | 1.632 | 9.1 |
| 102401 | 3 | 0.883 | 1.100 | 0.038 | 0.855 | 0.001 | 1.998 | 8.6 |

fit: gpu p50 = 0.115 ms + 7.52 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2200841, for 8 ms (half budget): 1048221
cpu fit: cpu p50 = 0.069 ms + 7.64 ns/dot x dots (R^2 0.995)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.262 | 0.491 | 0.004 | 0.083 | 0.000 | 0.525 | 130.7 |
| 5001 | 3 | 0.281 | 0.510 | 0.002 | 0.121 | 0.000 | 0.586 | 56.1 |
| 10001 | 3 | 0.329 | 0.532 | 0.008 | 0.175 | 0.000 | 0.682 | 32.9 |
| 20001 | 3 | 0.408 | 0.628 | 0.011 | 0.258 | 0.001 | 0.871 | 20.4 |
| 40001 | 3 | 0.578 | 0.789 | 0.021 | 0.447 | 0.001 | 1.242 | 14.4 |
| 80001 | 3 | 0.899 | 1.112 | 0.033 | 0.684 | 0.001 | 1.841 | 11.2 |
| 102401 | 3 | 1.059 | 1.270 | 0.040 | 0.845 | 0.001 | 2.184 | 10.3 |

fit: gpu p50 = 0.248 ms + 8.03 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2046212, for 8 ms (half budget): 965943
cpu fit: cpu p50 = 0.097 ms + 7.45 ns/dot x dots (R^2 0.992)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.466 | 0.657 | 0.002 | 0.064 | 0.001 | 0.718 | 23.3 |
| 80001 | 3 | 1.085 | 1.277 | 0.003 | 0.070 | 0.001 | 1.341 | 13.6 |

fit: gpu p50 = 0.259 ms + 10.32 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1590458, for 8 ms (half budget): 750206
cpu fit: cpu p50 = 0.062 ms + 0.10 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 0.593 | 0.775 | 0.003 | 0.067 | 0.002 | 0.854 | 27.7 |
| 81387 | 3 | 1.307 | 1.500 | 0.002 | 0.069 | 0.003 | 1.581 | 16.1 |

fit: gpu p50 = 0.338 ms + 11.90 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1372593, for 8 ms (half budget): 643919
cpu fit: cpu p50 = 0.066 ms + 0.04 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.439 | 0.652 | 0.001 | 0.067 | 0.001 | 0.722 | 21.9 |
| 80001 | 3 | 1.029 | 1.229 | 0.001 | 0.070 | 0.001 | 1.320 | 12.9 |

fit: gpu p50 = 0.242 ms + 9.83 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1670641, for 8 ms (half budget): 788946
cpu fit: cpu p50 = 0.066 ms + 0.04 ns/dot x dots (R^2 1.000)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.147 | 0.273 | 0.004 | 0.018 | 0.001 | 0.346 | 73.7 |
| 5001 | 3 | 0.156 | 0.298 | 0.004 | 0.018 | 0.001 | 0.354 | 31.2 |
| 10001 | 3 | 0.181 | 0.395 | 0.003 | 0.019 | 0.001 | 0.382 | 18.1 |
| 20001 | 3 | 0.251 | 0.462 | 0.001 | 0.018 | 0.001 | 0.459 | 12.5 |
| 40001 | 3 | 0.416 | 0.630 | 0.002 | 0.045 | 0.001 | 0.672 | 10.4 |
| 80001 | 3 | 0.728 | 0.948 | 0.001 | 0.043 | 0.001 | 0.993 | 9.1 |
| 102401 | 3 | 0.882 | 1.103 | 0.002 | 0.046 | 0.001 | 1.150 | 8.6 |

fit: gpu p50 = 0.116 ms + 7.53 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2198441, for 8 ms (half budget): 1047058
cpu fit: cpu p50 = 0.018 ms + 0.31 ns/dot x dots (R^2 0.772)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.262 | 0.496 | 0.006 | 0.041 | 0.001 | 0.498 | 130.8 |
| 5001 | 3 | 0.283 | 0.505 | 0.002 | 0.041 | 0.001 | 0.518 | 56.6 |
| 10001 | 3 | 0.325 | 0.535 | 0.007 | 0.041 | 0.001 | 0.566 | 32.5 |
| 20001 | 3 | 0.412 | 0.624 | 0.001 | 0.041 | 0.001 | 0.676 | 20.6 |
| 40001 | 3 | 0.582 | 0.780 | 0.001 | 0.066 | 0.001 | 0.867 | 14.5 |
| 80001 | 3 | 0.902 | 1.116 | 0.002 | 0.067 | 0.001 | 1.196 | 11.3 |
| 102401 | 3 | 1.058 | 1.268 | 0.002 | 0.068 | 0.001 | 1.350 | 10.3 |

fit: gpu p50 = 0.249 ms + 8.03 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2044378, for 8 ms (half budget): 965012
cpu fit: cpu p50 = 0.040 ms + 0.32 ns/dot x dots (R^2 0.807)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | compute | 0 | assemble | ring | 0.034 | 1 | 1 | 0.239 | 9.09 | 1.000 | 853807 | 0.037 | 0.45 |
| Mac17,4 (arm64) | Apple M5 | compute | 0 | death | ring | 0.034 | 1 | 1 | 0.295 | 12.73 | 1.000 | 605130 | 0.069 | 0.06 |
| Mac17,4 (arm64) | Apple M5 | compute | 0 | flow | mandala | 0.034 | 1 | 1 | 0.244 | 9.29 | 1.000 | 834909 | 0.052 | 0.27 |
| Mac17,4 (arm64) | Apple M5 | compute | 0 | flow | ring | 0.034 | 1 | 0 | 0.115 | 8.30 | 0.999 | 949590 | 0.023 | 0.31 |
| Mac17,4 (arm64) | Apple M5 | compute | 0 | flow | ring | 0.034 | 1 | 1 | 0.251 | 8.82 | 0.999 | 878725 | 0.046 | 0.31 |
| Mac17,4 (arm64) | Apple M5 | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 0.085 | 11.78 | 0.987 | 672015 | 0.003 | 43.89 |
| Mac17,4 (arm64) | Apple M5 | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 0.242 | 11.14 | 0.972 | 696262 | 0.028 | 43.86 |
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | assemble | ring | 0.034 | 1 | 1 | 0.231 | 8.44 | 1.000 | 920261 | 0.108 | 7.29 |
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | death | ring | 0.034 | 1 | 1 | 0.286 | 12.16 | 1.000 | 634079 | 0.181 | 8.44 |
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | flow | mandala | 0.034 | 1 | 1 | 0.232 | 8.56 | 1.000 | 906947 | 0.102 | 9.51 |
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | flow | ring | 0.034 | 1 | 0 | 0.115 | 7.52 | 0.999 | 1048221 | 0.069 | 7.64 |
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | flow | ring | 0.034 | 1 | 1 | 0.248 | 8.03 | 0.999 | 965943 | 0.097 | 7.45 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | assemble | ring | 0.034 | 1 | 1 | 0.259 | 10.32 | 1.000 | 750206 | 0.062 | 0.10 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | death | ring | 0.034 | 1 | 1 | 0.338 | 11.90 | 1.000 | 643919 | 0.066 | 0.04 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | mandala | 0.034 | 1 | 1 | 0.242 | 9.83 | 1.000 | 788946 | 0.066 | 0.04 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 0.116 | 7.53 | 0.999 | 1047058 | 0.018 | 0.31 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.249 | 8.03 | 0.999 | 965012 | 0.040 | 0.32 |
