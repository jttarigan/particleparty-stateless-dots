# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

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

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | compute | 0 | flow | ring | 0.034 | 1 | 0 | 0.115 | 8.30 | 0.999 | 949590 | 0.023 | 0.31 |
| Mac17,4 (arm64) | Apple M5 | compute | 0 | flow | ring | 0.034 | 1 | 1 | 0.251 | 8.82 | 0.999 | 878725 | 0.046 | 0.31 |
