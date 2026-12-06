# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / compute / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 5.338 | 6.473 | 0.036 | 0.646 | 0.010 | 7.097 | 249.6 |
| 81387 | 3 | 12.338 | 13.161 | 0.122 | 0.672 | 0.010 | 13.984 | 151.6 |

fit: gpu p50 = 2.842 ms + 116.67 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 118521, for 8 ms (half budget): 44208
cpu fit: cpu p50 = 0.637 ms + 0.43 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | compute | 0 | death | ring | 0.034 | 1 | 1 | 2.842 | 116.67 | 1.000 | 44208 | 0.637 | 0.43 |
