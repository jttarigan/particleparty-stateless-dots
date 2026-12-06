# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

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

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 0.085 | 11.78 | 0.987 | 672015 | 0.003 | 43.89 |
| Mac17,4 (arm64) | Apple M5 | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 0.242 | 11.14 | 0.972 | 696262 | 0.028 | 43.86 |
