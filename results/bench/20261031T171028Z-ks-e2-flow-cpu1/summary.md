# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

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

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 0.802 | 41.18 | 0.998 | 174783 | 1.618 | 44.89 |
| iPhone18,2 | Apple A19 Pro GPU | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 1.598 | 42.01 | 0.999 | 152385 | 1.916 | 36.38 |
