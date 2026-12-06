# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 5.669 | 5.899 | 0.023 | 1.049 | 0.013 | 6.949 | 283.4 |
| 80001 | 3 | 6.785 | 8.017 | 0.007 | 1.090 | 0.014 | 8.942 | 84.8 |

fit: gpu p50 = 5.297 ms + 18.60 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 611452, for 8 ms (half budget): 145323
cpu fit: cpu p50 = 1.035 ms + 0.68 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | stateless | 0 | flow | mandala | 0.034 | 1 | 1 | 5.297 | 18.60 | 1.000 | 145323 | 1.035 | 0.68 |
