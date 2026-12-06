# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.235 | 1.243 | 0.007 | 0.709 | 0.005 | 2.669 | 617.0 |
| 5001 | 3 | 1.338 | 1.347 | 0.028 | 1.153 | 0.005 | 3.233 | 267.6 |
| 10001 | 3 | 1.464 | 1.474 | 0.013 | 1.874 | 0.005 | 3.885 | 146.4 |
| 20001 | 3 | 1.875 | 1.887 | 0.009 | 1.720 | 0.003 | 4.274 | 93.7 |
| 40001 | 3 | 2.949 | 2.962 | 0.005 | 1.721 | 0.003 | 5.545 | 73.7 |
| 80001 | 3 | 5.118 | 5.136 | 0.006 | 2.196 | 0.003 | 8.561 | 64.0 |
| 102401 | 3 | 6.344 | 6.362 | 0.008 | 2.672 | 0.003 | 10.460 | 62.0 |

fit: gpu p50 = 0.991 ms + 51.61 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 303827, for 8 ms (half budget): 135822
cpu fit: cpu p50 = 1.200 ms + 14.05 ns/dot x dots (R^2 0.743)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.176 | 2.998 | 0.010 | 0.964 | 0.005 | 3.917 | 1087.4 |
| 5001 | 3 | 2.254 | 2.265 | 0.016 | 1.413 | 0.005 | 4.424 | 450.6 |
| 10001 | 3 | 2.399 | 2.413 | 0.015 | 2.129 | 0.005 | 5.106 | 239.9 |
| 20001 | 3 | 2.913 | 2.934 | 0.010 | 1.853 | 0.003 | 5.495 | 145.7 |
| 40001 | 3 | 3.997 | 4.030 | 0.015 | 1.823 | 0.003 | 6.732 | 99.9 |
| 80001 | 3 | 6.178 | 6.204 | 0.002 | 2.401 | 0.003 | 9.650 | 77.2 |
| 102401 | 3 | 7.406 | 7.440 | 0.011 | 2.738 | 0.003 | 11.704 | 72.3 |

fit: gpu p50 = 1.941 ms + 52.96 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 278139, for 8 ms (half budget): 114417
cpu fit: cpu p50 = 1.434 ms + 12.66 ns/dot x dots (R^2 0.709)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | cpu | 6 | flow | ring | 0.034 | 1 | 0 | 0.991 | 51.61 | 0.997 | 135822 | 1.200 | 14.05 |
| iPad14,1 | Apple A15 GPU | cpu | 6 | flow | ring | 0.034 | 1 | 1 | 1.941 | 52.96 | 0.999 | 114417 | 1.434 | 12.66 |
