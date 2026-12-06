# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / cpu x6 threads / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 4.160 | 4.479 | 0.021 | 2.109 | 0.005 | 7.090 | 208.0 |
| 80001 | 3 | 8.588 | 8.745 | 0.026 | 3.108 | 0.003 | 14.186 | 107.4 |

fit: gpu p50 = 2.683 ms + 73.81 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 189484, for 8 ms (half budget): 72028
cpu fit: cpu p50 = 1.776 ms + 16.65 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | cpu | 6 | flow | mandala | 0.034 | 1 | 1 | 2.683 | 73.81 | 1.000 | 72028 | 1.776 | 16.65 |
