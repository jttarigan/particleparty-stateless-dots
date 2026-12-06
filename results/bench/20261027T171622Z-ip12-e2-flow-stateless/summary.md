# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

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
| iPhone13,2 | Apple A14 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.430 | 84.14 | 0.998 | 78082 | 0.234 | 0.07 |
| iPhone13,2 | Apple A14 GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 2.784 | 87.88 | 0.999 | 59362 | 0.558 | 0.01 |
