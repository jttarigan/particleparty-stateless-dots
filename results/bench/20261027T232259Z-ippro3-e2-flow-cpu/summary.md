# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x8 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.478 | 1.502 | 0.006 | 1.316 | 0.013 | 3.857 | 738.7 |
| 5001 | 3 | 1.566 | 1.572 | 0.007 | 1.613 | 0.013 | 4.252 | 313.1 |
| 10001 | 3 | 1.712 | 1.719 | 0.001 | 1.586 | 0.011 | 4.394 | 171.1 |
| 20001 | 3 | 2.137 | 2.153 | 0.001 | 1.423 | 0.004 | 4.489 | 106.8 |
| 40001 | 3 | 3.052 | 3.082 | 0.007 | 1.695 | 0.003 | 5.811 | 76.3 |
| 80001 | 3 | 4.829 | 4.878 | 0.013 | 4.084 | 0.005 | 9.760 | 60.4 |
| 102401 | 3 | 5.829 | 5.861 | 0.005 | 4.537 | 0.006 | 11.754 | 56.9 |

fit: gpu p50 = 1.318 ms + 43.87 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 349980, for 8 ms (half budget): 152336
cpu fit: cpu p50 = 1.093 ms + 33.16 ns/dot x dots (R^2 0.918)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x8 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.959 | 5.135 | 0.001 | 1.458 | 0.011 | 5.679 | 1478.6 |
| 5001 | 3 | 3.079 | 3.112 | 0.005 | 1.903 | 0.014 | 6.296 | 615.7 |
| 10001 | 3 | 3.404 | 3.435 | 0.066 | 2.125 | 0.012 | 6.596 | 340.4 |
| 20001 | 3 | 3.850 | 3.974 | 0.118 | 1.357 | 0.004 | 6.219 | 192.5 |
| 40001 | 3 | 4.840 | 4.931 | 0.010 | 1.855 | 0.003 | 7.928 | 121.0 |
| 80001 | 3 | 6.640 | 6.717 | 0.021 | 2.885 | 0.005 | 11.895 | 83.0 |
| 102401 | 3 | 7.217 | 7.704 | 0.721 | 4.314 | 0.005 | 12.821 | 70.5 |

fit: gpu p50 = 2.951 ms + 43.69 ns/dot x dots (R^2 0.994); dots for a 16.7 ms frame alone: 314021, for 8 ms (half budget): 115574
cpu fit: cpu p50 = 1.410 ms + 23.24 ns/dot x dots (R^2 0.796)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | cpu | 8 | flow | ring | 0.034 | 1 | 0 | 1.318 | 43.87 | 0.999 | 152336 | 1.093 | 33.16 |
| iPad8,5 | Apple A12X GPU | cpu | 8 | flow | ring | 0.034 | 1 | 1 | 2.951 | 43.69 | 0.994 | 115574 | 1.410 | 23.24 |
