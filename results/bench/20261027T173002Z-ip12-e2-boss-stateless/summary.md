# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 6.164 | 6.601 | 0.027 | 0.553 | 0.006 | 7.684 | 308.2 |
| 80001 | 3 | 14.613 | 16.725 | 0.152 | 0.560 | 0.006 | 15.811 | 182.7 |

fit: gpu p50 = 3.347 ms + 140.83 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 94606, for 8 ms (half budget): 33041
cpu fit: cpu p50 = 0.551 ms + 0.11 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | stateless | 0 | flow | mandala | 0.034 | 1 | 1 | 3.347 | 140.83 | 1.000 | 33041 | 0.551 | 0.11 |
