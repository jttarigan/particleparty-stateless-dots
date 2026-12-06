# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / compute / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.429 | 0.642 | 0.001 | 0.057 | 0.001 | 0.715 | 21.5 |
| 80001 | 3 | 0.987 | 1.182 | 0.001 | 0.073 | 0.001 | 1.284 | 12.3 |

fit: gpu p50 = 0.244 ms + 9.29 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1768171, for 8 ms (half budget): 834909
cpu fit: cpu p50 = 0.052 ms + 0.27 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | compute | 0 | flow | mandala | 0.034 | 1 | 1 | 0.244 | 9.29 | 1.000 | 834909 | 0.052 | 0.27 |
