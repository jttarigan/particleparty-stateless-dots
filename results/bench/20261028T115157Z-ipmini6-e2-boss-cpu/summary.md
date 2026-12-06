# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / cpu x6 threads / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 2.918 | 4.049 | 0.009 | 1.856 | 0.002 | 5.435 | 145.9 |
| 80001 | 3 | 6.191 | 6.221 | 0.005 | 2.850 | 0.003 | 10.539 | 77.4 |

fit: gpu p50 = 1.827 ms + 54.56 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 272078, for 8 ms (half budget): 113156
cpu fit: cpu p50 = 1.525 ms + 16.56 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | cpu | 6 | flow | mandala | 0.034 | 1 | 1 | 1.827 | 54.56 | 1.000 | 113156 | 1.525 | 16.56 |
