# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 3.334 | 4.202 | 0.018 | 0.496 | 0.005 | 4.630 | 166.7 |
| 80001 | 3 | 7.975 | 8.300 | 0.310 | 0.503 | 0.005 | 9.030 | 99.7 |

fit: gpu p50 = 1.788 ms + 77.34 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 192420, for 8 ms (half budget): 80322
cpu fit: cpu p50 = 0.493 ms + 0.12 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | stateless | 0 | assemble | ring | 0.034 | 1 | 1 | 1.788 | 77.34 | 1.000 | 80322 | 0.493 | 0.12 |
