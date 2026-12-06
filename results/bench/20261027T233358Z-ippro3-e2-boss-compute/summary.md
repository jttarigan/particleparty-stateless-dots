# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / compute / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 3.977 | 4.458 | 0.013 | 1.160 | 0.012 | 5.688 | 198.9 |
| 80001 | 3 | 6.160 | 7.466 | 0.062 | 1.240 | 0.016 | 8.430 | 77.0 |

fit: gpu p50 = 3.250 ms + 36.38 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 368922, for 8 ms (half budget): 130582
cpu fit: cpu p50 = 1.133 ms + 1.33 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | compute | 0 | flow | mandala | 0.034 | 1 | 1 | 3.250 | 36.38 | 1.000 | 130582 | 1.133 | 1.33 |
