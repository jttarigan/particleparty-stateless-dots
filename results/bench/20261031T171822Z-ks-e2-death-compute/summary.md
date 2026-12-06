# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / compute / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 0.790 | 2.472 | 0.739 | 0.408 | 0.005 | 1.895 | 36.9 |
| 81387 | 3 | 1.681 | 1.754 | 0.007 | 0.406 | 0.005 | 2.327 | 20.7 |

fit: gpu p50 = 0.472 ms + 14.86 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1090047, for 8 ms (half budget): 506602
cpu fit: cpu p50 = 0.408 ms + -0.03 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | compute | 0 | death | ring | 0.034 | 1 | 1 | 0.472 | 14.86 | 1.000 | 506602 | 0.408 | -0.03 |
