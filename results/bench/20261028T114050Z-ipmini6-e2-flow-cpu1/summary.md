# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.230 | 1.240 | 0.003 | 1.244 | 0.005 | 3.197 | 614.8 |
| 5001 | 3 | 1.341 | 1.349 | 0.007 | 2.001 | 0.004 | 4.039 | 268.2 |
| 10001 | 3 | 1.473 | 1.480 | 0.006 | 1.965 | 0.002 | 4.333 | 147.2 |
| 20001 | 3 | 1.871 | 1.885 | 0.005 | 2.586 | 0.003 | 5.237 | 93.6 |
| 40001 | 3 | 2.894 | 2.905 | 0.003 | 4.209 | 0.003 | 7.598 | 72.4 |
| 80001 | 3 | 5.086 | 5.114 | 0.003 | 6.665 | 0.003 | 12.351 | 63.6 |
| 102401 | 3 | 6.290 | 6.354 | 0.010 | 8.057 | 0.003 | 14.920 | 61.4 |

fit: gpu p50 = 0.992 ms + 51.06 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 307070, for 8 ms (half budget): 137263
cpu fit: cpu p50 = 1.374 ms + 65.94 ns/dot x dots (R^2 0.995)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.169 | 3.006 | 0.001 | 1.494 | 0.005 | 4.272 | 1084.0 |
| 5001 | 3 | 2.255 | 2.266 | 0.007 | 2.199 | 0.004 | 5.388 | 450.9 |
| 10001 | 3 | 2.398 | 2.413 | 0.002 | 2.710 | 0.003 | 5.938 | 239.8 |
| 20001 | 3 | 2.899 | 2.919 | 0.008 | 3.917 | 0.003 | 7.404 | 144.9 |
| 40001 | 3 | 3.995 | 4.026 | 0.018 | 6.792 | 0.003 | 11.384 | 99.9 |
| 80001 | 3 | 6.039 | 6.140 | 0.010 | 6.368 | 0.003 | 13.008 | 75.5 |
| 102401 | 3 | 7.389 | 7.425 | 0.033 | 8.155 | 0.003 | 16.243 | 72.2 |

fit: gpu p50 = 1.941 ms + 52.25 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 281880, for 8 ms (half budget): 115951
cpu fit: cpu p50 = 2.299 ms + 59.91 ns/dot x dots (R^2 0.844)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 0.992 | 51.06 | 0.997 | 137263 | 1.374 | 65.94 |
| iPad14,1 | Apple A15 GPU | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 1.941 | 52.25 | 0.998 | 115951 | 2.299 | 59.91 |
