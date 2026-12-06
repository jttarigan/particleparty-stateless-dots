# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 1.671 | 1.800 | 0.011 | 0.036 | 0.001 | 6.246 | 83.5 |
| 40001 | 3 | 0.863 | 2.546 | 0.029 | 0.036 | 0.001 | 6.450 | 21.6 |
| 80001 | 3 | 1.133 | 3.767 | 0.036 | 0.035 | 0.001 | 6.643 | 14.2 |
| 102401 | 3 | 1.270 | 4.390 | 0.016 | 0.035 | 0.001 | 6.629 | 12.4 |

fit: gpu p50 = 1.386 ms + -2.51 ns/dot x dots (R^2 0.078); dots for a 16.7 ms frame alone: n/a, for 8 ms (half budget): n/a
cpu fit: cpu p50 = 0.036 ms + -0.00 ns/dot x dots (R^2 0.938)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 1.386 | -2.51 | 0.078 | n/a | 0.036 | -0.00 |
