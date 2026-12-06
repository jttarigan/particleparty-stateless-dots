# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 2.878 | 4.232 | 0.009 | 1.864 | 0.003 | 5.415 | 143.9 |
| 80001 | 3 | 6.146 | 6.461 | 0.010 | 2.476 | 0.003 | 9.753 | 76.8 |

fit: gpu p50 = 1.789 ms + 54.45 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 273266, for 8 ms (half budget): 114052
cpu fit: cpu p50 = 1.661 ms + 10.19 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | cpu | 6 | assemble | ring | 0.034 | 1 | 1 | 1.789 | 54.45 | 1.000 | 114052 | 1.661 | 10.19 |
