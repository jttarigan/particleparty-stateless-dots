# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 4.598 | 5.976 | 0.029 | 0.506 | 0.008 | 5.912 | 215.0 |
| 81387 | 3 | 8.412 | 11.330 | 0.600 | 0.506 | 0.008 | 9.779 | 103.4 |

fit: gpu p50 = 3.238 ms + 63.57 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 211284, for 8 ms (half budget): 74906
cpu fit: cpu p50 = 0.506 ms + -0.00 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | stateless | 0 | death | ring | 0.034 | 1 | 1 | 3.238 | 63.57 | 1.000 | 74906 | 0.506 | -0.00 |
