# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.594 | 1.599 | 0.001 | 0.590 | 0.012 | 3.132 | 796.4 |
| 5001 | 3 | 1.787 | 1.793 | 0.001 | 0.597 | 0.012 | 3.366 | 357.4 |
| 10001 | 3 | 2.145 | 2.153 | 0.001 | 0.597 | 0.012 | 3.713 | 214.5 |
| 20001 | 3 | 2.946 | 2.960 | 0.013 | 0.609 | 0.013 | 4.592 | 147.3 |
| 40001 | 3 | 4.616 | 4.641 | 0.016 | 0.618 | 0.014 | 6.295 | 115.4 |
| 80001 | 3 | 6.090 | 7.515 | 0.235 | 0.625 | 0.015 | 7.595 | 76.1 |
| 102401 | 3 | 6.555 | 7.353 | 0.180 | 0.615 | 0.013 | 8.070 | 64.0 |

fit: gpu p50 = 1.776 ms + 51.27 ns/dot x dots (R^2 0.958); dots for a 16.7 ms frame alone: 290517, for 8 ms (half budget): 121398
cpu fit: cpu p50 = 0.598 ms + 0.27 ns/dot x dots (R^2 0.653)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 3.053 | 4.125 | 0.004 | 1.006 | 0.012 | 4.727 | 1525.8 |
| 5001 | 3 | 3.303 | 3.330 | 0.000 | 1.090 | 0.015 | 5.457 | 660.5 |
| 10001 | 3 | 3.848 | 3.866 | 0.016 | 1.089 | 0.015 | 5.999 | 384.7 |
| 20001 | 3 | 4.573 | 4.771 | 0.007 | 1.095 | 0.014 | 6.818 | 228.7 |
| 40001 | 3 | 6.404 | 6.479 | 0.017 | 1.110 | 0.016 | 8.614 | 160.1 |
| 80001 | 3 | 6.368 | 7.839 | 0.143 | 1.090 | 0.015 | 8.672 | 79.6 |
| 102401 | 3 | 6.266 | 8.118 | 0.066 | 1.094 | 0.015 | 8.667 | 61.2 |

fit: gpu p50 = 3.622 ms + 32.62 ns/dot x dots (R^2 0.745); dots for a 16.7 ms frame alone: 399984, for 8 ms (half budget): 134209
cpu fit: cpu p50 = 1.070 ms + 0.34 ns/dot x dots (R^2 0.150)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.776 | 51.27 | 0.958 | 121398 | 0.598 | 0.27 |
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 3.622 | 32.62 | 0.745 | 134209 | 1.070 | 0.34 |
