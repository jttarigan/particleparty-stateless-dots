# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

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

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 1.343 | 67.49 | 0.996 | 98642 | 1.530 | 65.57 |
| iPhone13,2 | Apple A14 GPU | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 2.695 | 71.57 | 0.999 | 74117 | 2.037 | 67.55 |
