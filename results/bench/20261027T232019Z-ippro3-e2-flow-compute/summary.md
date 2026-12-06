# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.600 | 1.607 | 0.001 | 0.726 | 0.014 | 3.236 | 799.6 |
| 5001 | 3 | 1.668 | 1.683 | 0.002 | 0.731 | 0.015 | 3.356 | 333.6 |
| 10001 | 3 | 1.835 | 1.864 | 0.003 | 0.730 | 0.014 | 3.534 | 183.5 |
| 20001 | 3 | 2.275 | 2.301 | 0.001 | 0.734 | 0.015 | 3.976 | 113.7 |
| 40001 | 3 | 3.244 | 3.264 | 0.004 | 0.738 | 0.015 | 4.961 | 81.1 |
| 80001 | 3 | 5.192 | 5.218 | 0.005 | 0.752 | 0.015 | 6.926 | 64.9 |
| 102401 | 3 | 6.270 | 6.296 | 0.003 | 0.756 | 0.016 | 8.014 | 61.2 |

fit: gpu p50 = 1.404 ms + 47.25 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 323113, for 8 ms (half budget): 139608
cpu fit: cpu p50 = 0.727 ms + 0.29 ns/dot x dots (R^2 0.981)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.079 | 4.896 | 0.004 | 1.135 | 0.012 | 4.910 | 1538.6 |
| 5001 | 3 | 3.204 | 3.240 | 0.008 | 1.208 | 0.015 | 5.339 | 640.6 |
| 10001 | 3 | 3.509 | 3.543 | 0.009 | 1.212 | 0.016 | 5.666 | 350.9 |
| 20001 | 3 | 3.888 | 4.100 | 0.010 | 1.227 | 0.016 | 6.228 | 194.4 |
| 40001 | 3 | 5.044 | 5.115 | 0.016 | 1.238 | 0.016 | 7.399 | 126.1 |
| 80001 | 3 | 6.419 | 7.047 | 0.246 | 1.242 | 0.017 | 8.760 | 80.2 |
| 102401 | 3 | 5.920 | 8.024 | 0.300 | 1.240 | 0.016 | 8.298 | 57.8 |

fit: gpu p50 = 3.234 ms + 32.48 ns/dot x dots (R^2 0.900); dots for a 16.7 ms frame alone: 413635, for 8 ms (half budget): 146732
cpu fit: cpu p50 = 1.192 ms + 0.61 ns/dot x dots (R^2 0.420)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | compute | 0 | flow | ring | 0.034 | 1 | 0 | 1.404 | 47.25 | 0.999 | 139608 | 0.727 | 0.29 |
| iPad8,5 | Apple A12X GPU | compute | 0 | flow | ring | 0.034 | 1 | 1 | 3.234 | 32.48 | 0.900 | 146732 | 1.192 | 0.61 |
