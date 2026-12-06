# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 4.841 | 5.465 | 0.021 | 0.544 | 0.006 | 6.303 | 242.0 |
| 80001 | 3 | 10.889 | 11.327 | 0.084 | 0.553 | 0.006 | 12.326 | 136.1 |

fit: gpu p50 = 2.825 ms + 100.80 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 137344, for 8 ms (half budget): 51336
cpu fit: cpu p50 = 0.540 ms + 0.16 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | stateless | 0 | assemble | ring | 0.034 | 1 | 1 | 2.825 | 100.80 | 1.000 | 51336 | 0.540 | 0.16 |
