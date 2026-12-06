# Bench summary (4 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 2 | 4.723 | 5.030 | 0.042 | 0.492 | 0.006 | 5.988 | 236.2 |
| 80001 | 2 | 10.459 | 11.256 | 0.192 | 0.615 | 0.006 | 12.004 | 130.7 |

fit: gpu p50 = 2.811 ms + 95.59 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 144982, for 8 ms (half budget): 54280

## Cost model per configuration

| device | gpu | phase | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | assemble | 0.034 | 1 | 1 | 2.811 | 95.59 | 1.000 | 54280 |
