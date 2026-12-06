# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / compute / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 3.601 | 6.218 | 0.012 | 0.599 | 0.008 | 5.125 | 168.4 |
| 81387 | 3 | 8.475 | 8.873 | 0.012 | 0.604 | 0.008 | 9.862 | 104.1 |

fit: gpu p50 = 1.864 ms + 81.23 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 182276, for 8 ms (half budget): 75540
cpu fit: cpu p50 = 0.597 ms + 0.08 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | compute | 0 | death | ring | 0.034 | 1 | 1 | 1.864 | 81.23 | 1.000 | 75540 | 0.597 | 0.08 |
