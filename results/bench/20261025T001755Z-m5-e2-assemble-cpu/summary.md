# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.400 | 0.634 | 0.002 | 0.254 | 0.001 | 0.863 | 20.0 |
| 80001 | 3 | 0.907 | 1.129 | 0.002 | 0.692 | 0.001 | 1.868 | 11.3 |

fit: gpu p50 = 0.231 ms + 8.44 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1947309, for 8 ms (half budget): 920261
cpu fit: cpu p50 = 0.108 ms + 7.29 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | assemble | ring | 0.034 | 1 | 1 | 0.231 | 8.44 | 1.000 | 920261 | 0.108 | 7.29 |
