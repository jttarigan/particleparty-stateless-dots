# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / compute / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 4.356 | 4.970 | 0.021 | 0.617 | 0.006 | 6.087 | 217.8 |
| 80001 | 3 | 9.638 | 9.951 | 0.140 | 0.628 | 0.006 | 11.260 | 120.5 |

fit: gpu p50 = 2.595 ms + 88.03 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 159874, for 8 ms (half budget): 61391
cpu fit: cpu p50 = 0.613 ms + 0.19 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | compute | 0 | assemble | ring | 0.034 | 1 | 1 | 2.595 | 88.03 | 1.000 | 61391 | 0.613 | 0.19 |
