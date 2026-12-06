# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.290 | 1.303 | 0.003 | 0.292 | 0.005 | 2.371 | 644.7 |
| 5001 | 3 | 1.414 | 1.427 | 0.006 | 0.292 | 0.005 | 2.495 | 282.8 |
| 10001 | 3 | 1.563 | 1.577 | 0.007 | 0.293 | 0.005 | 2.642 | 156.2 |
| 20001 | 3 | 2.048 | 2.067 | 0.007 | 0.292 | 0.005 | 3.139 | 102.4 |
| 40001 | 3 | 3.185 | 3.207 | 0.010 | 0.298 | 0.005 | 4.287 | 79.6 |
| 80001 | 3 | 5.499 | 5.522 | 0.016 | 0.296 | 0.005 | 6.599 | 68.7 |
| 102401 | 3 | 6.811 | 6.846 | 0.009 | 0.302 | 0.005 | 7.938 | 66.5 |

fit: gpu p50 = 1.055 ms + 55.60 ns/dot x dots (R^2 0.998); dots for a 16.7 ms frame alone: 280825, for 8 ms (half budget): 124899
cpu fit: cpu p50 = 0.292 ms + 0.08 ns/dot x dots (R^2 0.745)

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.222 | 3.037 | 0.022 | 0.553 | 0.005 | 3.648 | 1110.3 |
| 5001 | 3 | 2.321 | 2.334 | 0.017 | 0.547 | 0.005 | 3.680 | 464.2 |
| 10001 | 3 | 2.487 | 2.503 | 0.014 | 0.556 | 0.005 | 3.839 | 248.7 |
| 20001 | 3 | 3.028 | 3.057 | 0.019 | 0.549 | 0.005 | 4.352 | 151.4 |
| 40001 | 3 | 4.194 | 4.232 | 0.027 | 0.555 | 0.005 | 5.522 | 104.8 |
| 80001 | 3 | 6.536 | 6.579 | 0.024 | 0.565 | 0.005 | 7.892 | 81.7 |
| 102401 | 3 | 7.851 | 7.897 | 0.023 | 0.567 | 0.005 | 9.130 | 76.7 |

fit: gpu p50 = 1.983 ms + 56.88 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 258216, for 8 ms (half budget): 105782
cpu fit: cpu p50 = 0.550 ms + 0.17 ns/dot x dots (R^2 0.818)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | compute | 0 | flow | ring | 0.034 | 1 | 0 | 1.055 | 55.60 | 0.998 | 124899 | 0.292 | 0.08 |
| iPad14,1 | Apple A15 GPU | compute | 0 | flow | ring | 0.034 | 1 | 1 | 1.983 | 56.88 | 0.999 | 105782 | 0.550 | 0.17 |
