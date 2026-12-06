# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.748 | 1.772 | 0.012 | 0.292 | 0.006 | 2.916 | 873.6 |
| 5001 | 3 | 1.901 | 1.923 | 0.032 | 0.296 | 0.006 | 3.096 | 380.2 |
| 10001 | 3 | 2.090 | 2.125 | 0.035 | 0.295 | 0.006 | 3.298 | 209.0 |
| 20001 | 3 | 2.675 | 2.709 | 0.023 | 0.300 | 0.006 | 3.889 | 133.7 |
| 40001 | 3 | 4.157 | 4.231 | 0.067 | 0.300 | 0.006 | 5.415 | 103.9 |
| 80001 | 3 | 7.274 | 7.373 | 0.031 | 0.309 | 0.006 | 8.544 | 90.9 |
| 102401 | 3 | 9.038 | 9.123 | 0.021 | 0.313 | 0.006 | 10.316 | 88.3 |

fit: gpu p50 = 1.404 ms + 73.47 ns/dot x dots (R^2 0.997); dots for a 16.7 ms frame alone: 207791, for 8 ms (half budget): 89784
cpu fit: cpu p50 = 0.294 ms + 0.19 ns/dot x dots (R^2 0.960)

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.063 | 3.290 | 0.001 | 0.604 | 0.006 | 4.671 | 1530.6 |
| 5001 | 3 | 3.180 | 3.211 | 0.021 | 0.632 | 0.006 | 4.812 | 635.8 |
| 10001 | 3 | 3.465 | 3.620 | 0.016 | 0.629 | 0.006 | 5.088 | 346.5 |
| 20001 | 3 | 4.259 | 4.379 | 0.314 | 0.624 | 0.006 | 5.897 | 212.9 |
| 40001 | 3 | 5.868 | 6.021 | 0.382 | 0.632 | 0.006 | 7.552 | 146.7 |
| 80001 | 3 | 9.034 | 9.147 | 0.048 | 0.632 | 0.006 | 10.699 | 112.9 |
| 102401 | 3 | 10.737 | 10.880 | 0.025 | 0.637 | 0.006 | 12.463 | 104.9 |

fit: gpu p50 = 2.776 ms + 77.76 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 178678, for 8 ms (half budget): 67179
cpu fit: cpu p50 = 0.621 ms + 0.16 ns/dot x dots (R^2 0.357)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | compute | 0 | flow | ring | 0.034 | 1 | 0 | 1.404 | 73.47 | 0.997 | 89784 | 0.294 | 0.19 |
| iPhone13,2 | Apple A14 GPU | compute | 0 | flow | ring | 0.034 | 1 | 1 | 2.776 | 77.76 | 0.999 | 67179 | 0.621 | 0.16 |
