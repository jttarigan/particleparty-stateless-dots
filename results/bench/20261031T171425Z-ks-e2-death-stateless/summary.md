# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 0.770 | 1.980 | 0.293 | 0.344 | 0.005 | 1.799 | 36.0 |
| 81387 | 3 | 1.621 | 1.675 | 0.008 | 0.345 | 0.005 | 2.194 | 19.9 |

fit: gpu p50 = 0.467 ms + 14.18 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1142552, for 8 ms (half budget): 531200
cpu fit: cpu p50 = 0.344 ms + 0.02 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | death | ring | 0.034 | 1 | 1 | 0.467 | 14.18 | 1.000 | 531200 | 0.344 | 0.02 |
