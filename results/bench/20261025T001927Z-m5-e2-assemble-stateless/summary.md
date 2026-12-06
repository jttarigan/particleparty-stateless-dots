# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase assemble / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.466 | 0.657 | 0.002 | 0.064 | 0.001 | 0.718 | 23.3 |
| 80001 | 3 | 1.085 | 1.277 | 0.003 | 0.070 | 0.001 | 1.341 | 13.6 |

fit: gpu p50 = 0.259 ms + 10.32 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1590458, for 8 ms (half budget): 750206
cpu fit: cpu p50 = 0.062 ms + 0.10 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | assemble | ring | 0.034 | 1 | 1 | 0.259 | 10.32 | 1.000 | 750206 | 0.062 | 0.10 |
