# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 1.087 | 2.123 | 1.499 | 0.129 | 0.003 | 1.842 | 54.4 |
| 40001 | 3 | 0.600 | 1.695 | 0.754 | 0.092 | 0.002 | 1.177 | 15.0 |
| 80001 | 3 | 1.337 | 3.415 | 1.653 | 0.147 | 0.003 | 2.026 | 16.7 |
| 102401 | 3 | 2.202 | 3.412 | 1.516 | 0.140 | 0.003 | 2.611 | 21.5 |

fit: gpu p50 = 0.419 ms + 14.65 ns/dot x dots (R^2 0.667); dots for a 16.7 ms frame alone: 1109536, for 8 ms (half budget): 517602
cpu fit: cpu p50 = 0.104 ms + 0.38 ns/dot x dots (R^2 0.333)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.419 | 14.65 | 0.667 | 517602 | 0.104 | 0.38 |
