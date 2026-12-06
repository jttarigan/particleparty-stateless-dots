# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 3.441 | 5.133 | 0.013 | 1.965 | 0.005 | 6.109 | 160.9 |
| 81387 | 3 | 8.018 | 8.414 | 0.026 | 2.943 | 0.006 | 12.587 | 98.5 |

fit: gpu p50 = 1.810 ms + 76.28 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 194813, for 8 ms (half budget): 81153
cpu fit: cpu p50 = 1.616 ms + 16.30 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | cpu | 6 | death | ring | 0.034 | 1 | 1 | 1.810 | 76.28 | 1.000 | 81153 | 1.616 | 16.30 |
