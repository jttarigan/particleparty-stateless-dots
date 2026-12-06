# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / compute / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.698 | 2.457 | 0.958 | 0.386 | 0.003 | 1.907 | 34.9 |
| 80001 | 3 | 1.391 | 1.633 | 0.009 | 0.386 | 0.003 | 2.036 | 17.4 |

fit: gpu p50 = 0.467 ms + 11.56 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1401869, for 8 ms (half budget): 651761
cpu fit: cpu p50 = 0.386 ms + -0.00 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | assemble | ring | 0.034 | 1 | 1 | 0.467 | 11.56 | 1.000 | 651761 | 0.386 | -0.00 |
