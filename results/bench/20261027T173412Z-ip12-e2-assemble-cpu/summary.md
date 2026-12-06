# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / cpu x6 threads / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 4.322 | 6.799 | 0.086 | 2.056 | 0.005 | 7.224 | 216.1 |
| 80001 | 3 | 9.063 | 9.430 | 0.061 | 2.468 | 0.003 | 13.662 | 113.3 |

fit: gpu p50 = 2.741 ms + 79.02 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 176255, for 8 ms (half budget): 66543
cpu fit: cpu p50 = 1.918 ms + 6.87 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | cpu | 6 | assemble | ring | 0.034 | 1 | 1 | 2.741 | 79.02 | 1.000 | 66543 | 1.918 | 6.87 |
