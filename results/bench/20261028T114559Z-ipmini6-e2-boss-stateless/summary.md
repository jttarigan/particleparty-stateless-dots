# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad14,1 / Apple A15 GPU / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 4.700 | 6.080 | 0.006 | 0.496 | 0.005 | 5.987 | 235.0 |
| 80001 | 3 | 8.073 | 9.783 | 0.259 | 0.496 | 0.005 | 9.478 | 100.9 |

fit: gpu p50 = 3.575 ms + 56.22 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 232895, for 8 ms (half budget): 78693
cpu fit: cpu p50 = 0.495 ms + 0.01 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad14,1 | Apple A15 GPU | stateless | 0 | flow | mandala | 0.034 | 1 | 1 | 3.575 | 56.22 | 1.000 | 78693 | 0.495 | 0.01 |
