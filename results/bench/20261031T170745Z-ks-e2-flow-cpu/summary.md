# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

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

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | flow | ring | 0.034 | 1 | 0 | 0.797 | 41.45 | 0.998 | 173771 | 0.699 | 17.63 |
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | flow | ring | 0.034 | 1 | 1 | 1.239 | 47.45 | 0.956 | 142490 | 0.887 | 16.32 |
