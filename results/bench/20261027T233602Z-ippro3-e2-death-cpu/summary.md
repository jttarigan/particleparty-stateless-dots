# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x8 threads / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 4.378 | 4.957 | 0.047 | 1.584 | 0.005 | 6.702 | 204.7 |
| 81387 | 3 | 6.865 | 8.825 | 1.188 | 3.598 | 0.006 | 12.890 | 84.3 |

fit: gpu p50 = 3.492 ms + 41.44 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 318003, for 8 ms (half budget): 108785
cpu fit: cpu p50 = 0.866 ms + 33.57 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | cpu | 8 | death | ring | 0.034 | 1 | 1 | 3.492 | 41.44 | 1.000 | 108785 | 0.866 | 33.57 |
