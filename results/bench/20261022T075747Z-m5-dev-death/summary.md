# Bench summary (4 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 2 | 0.599 | 1.060 | 0.009 | 0.061 | 0.002 | 0.903 | 28.0 |
| 81387 | 2 | 1.308 | 2.100 | 0.001 | 0.064 | 0.003 | 1.631 | 16.1 |

fit: gpu p50 = 0.347 ms + 11.81 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1382240, for 8 ms (half budget): 648065

## Cost model per configuration

| device | gpu | phase | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | death | 0.034 | 1 | 1 | 0.347 | 11.81 | 1.000 | 648065 |
