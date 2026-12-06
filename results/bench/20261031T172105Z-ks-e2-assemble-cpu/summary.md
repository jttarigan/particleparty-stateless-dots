# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x6 threads / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 2.406 | 2.554 | 0.016 | 1.563 | 0.003 | 4.480 | 120.3 |
| 80001 | 3 | 5.496 | 5.829 | 0.061 | 2.118 | 0.003 | 8.968 | 68.7 |

fit: gpu p50 = 1.376 ms + 51.49 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 297010, for 8 ms (half budget): 128634
cpu fit: cpu p50 = 1.378 ms + 9.26 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | assemble | ring | 0.034 | 1 | 1 | 1.376 | 51.49 | 1.000 | 128634 | 1.378 | 9.26 |
