# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 4.661 | 4.869 | 0.074 | 1.043 | 0.013 | 6.182 | 233.0 |
| 80001 | 3 | 6.388 | 7.853 | 0.076 | 1.095 | 0.015 | 8.727 | 79.8 |

fit: gpu p50 = 4.085 ms + 28.78 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 437256, for 8 ms (half budget): 136022
cpu fit: cpu p50 = 1.025 ms + 0.86 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | stateless | 0 | assemble | ring | 0.034 | 1 | 1 | 4.085 | 28.78 | 1.000 | 136022 | 1.025 | 0.86 |
