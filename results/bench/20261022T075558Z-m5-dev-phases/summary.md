# Bench summary (4 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 2 | 0.420 | 0.537 | 0.003 | 0.041 | 0.001 | 0.689 | 21.0 |
| 80001 | 2 | 0.975 | 1.222 | 0.003 | 0.064 | 0.001 | 1.262 | 12.2 |

fit: gpu p50 = 0.236 ms + 9.24 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1779080, for 8 ms (half budget): 840515

## Cost model per configuration

| device | gpu | phase | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | assemble | 0.034 | 1 | 1 | 0.236 | 9.24 | 1.000 | 840515 |
