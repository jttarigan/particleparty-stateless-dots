# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / compute / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 3.850 | 4.188 | 0.031 | 1.164 | 0.013 | 5.457 | 192.5 |
| 80001 | 3 | 6.536 | 7.292 | 0.095 | 1.240 | 0.016 | 8.840 | 81.7 |

fit: gpu p50 = 2.955 ms + 44.77 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 306361, for 8 ms (half budget): 112698
cpu fit: cpu p50 = 1.138 ms + 1.26 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | compute | 0 | assemble | ring | 0.034 | 1 | 1 | 2.955 | 44.77 | 1.000 | 112698 | 1.138 | 1.26 |
