# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x6 threads / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 2.791 | 3.023 | 0.071 | 1.814 | 0.005 | 5.066 | 130.5 |
| 81387 | 3 | 6.814 | 6.996 | 0.108 | 2.833 | 0.005 | 11.302 | 83.7 |

fit: gpu p50 = 1.357 ms + 67.05 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 228378, for 8 ms (half budget): 99072
cpu fit: cpu p50 = 1.451 ms + 16.98 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | death | ring | 0.034 | 1 | 1 | 1.357 | 67.05 | 1.000 | 99072 | 1.451 | 16.98 |
