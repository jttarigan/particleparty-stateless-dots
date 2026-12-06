# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.696 | 2.419 | 0.071 | 0.344 | 0.003 | 1.777 | 34.8 |
| 80001 | 3 | 1.339 | 1.492 | 0.047 | 0.344 | 0.003 | 1.911 | 16.7 |

fit: gpu p50 = 0.482 ms + 10.72 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1509881, for 8 ms (half budget): 701238
cpu fit: cpu p50 = 0.344 ms + 0.01 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | assemble | ring | 0.034 | 1 | 1 | 0.482 | 10.72 | 1.000 | 701238 | 0.344 | 0.01 |
