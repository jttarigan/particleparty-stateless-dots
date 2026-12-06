# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 6.412 | 7.140 | 0.058 | 0.553 | 0.010 | 7.947 | 299.8 |
| 81387 | 3 | 15.152 | 16.062 | 0.464 | 0.562 | 0.010 | 16.345 | 186.2 |

fit: gpu p50 = 3.296 ms + 145.67 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 91804, for 8 ms (half budget): 32288
cpu fit: cpu p50 = 0.549 ms + 0.16 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | stateless | 0 | death | ring | 0.034 | 1 | 1 | 3.296 | 145.67 | 1.000 | 32288 | 0.549 | 0.16 |
