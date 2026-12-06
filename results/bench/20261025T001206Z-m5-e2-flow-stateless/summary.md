# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.147 | 0.273 | 0.004 | 0.018 | 0.001 | 0.346 | 73.7 |
| 5001 | 3 | 0.156 | 0.298 | 0.004 | 0.018 | 0.001 | 0.354 | 31.2 |
| 10001 | 3 | 0.181 | 0.395 | 0.003 | 0.019 | 0.001 | 0.382 | 18.1 |
| 20001 | 3 | 0.251 | 0.462 | 0.001 | 0.018 | 0.001 | 0.459 | 12.5 |
| 40001 | 3 | 0.416 | 0.630 | 0.002 | 0.045 | 0.001 | 0.672 | 10.4 |
| 80001 | 3 | 0.728 | 0.948 | 0.001 | 0.043 | 0.001 | 0.993 | 9.1 |
| 102401 | 3 | 0.882 | 1.103 | 0.002 | 0.046 | 0.001 | 1.150 | 8.6 |

fit: gpu p50 = 0.116 ms + 7.53 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2198441, for 8 ms (half budget): 1047058
cpu fit: cpu p50 = 0.018 ms + 0.31 ns/dot x dots (R^2 0.772)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.262 | 0.496 | 0.006 | 0.041 | 0.001 | 0.498 | 130.8 |
| 5001 | 3 | 0.283 | 0.505 | 0.002 | 0.041 | 0.001 | 0.518 | 56.6 |
| 10001 | 3 | 0.325 | 0.535 | 0.007 | 0.041 | 0.001 | 0.566 | 32.5 |
| 20001 | 3 | 0.412 | 0.624 | 0.001 | 0.041 | 0.001 | 0.676 | 20.6 |
| 40001 | 3 | 0.582 | 0.780 | 0.001 | 0.066 | 0.001 | 0.867 | 14.5 |
| 80001 | 3 | 0.902 | 1.116 | 0.002 | 0.067 | 0.001 | 1.196 | 11.3 |
| 102401 | 3 | 1.058 | 1.268 | 0.002 | 0.068 | 0.001 | 1.350 | 10.3 |

fit: gpu p50 = 0.249 ms + 8.03 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2044378, for 8 ms (half budget): 965012
cpu fit: cpu p50 = 0.040 ms + 0.32 ns/dot x dots (R^2 0.807)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 0.116 | 7.53 | 0.999 | 1047058 | 0.018 | 0.31 |
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.249 | 8.03 | 0.999 | 965012 | 0.040 | 0.32 |
