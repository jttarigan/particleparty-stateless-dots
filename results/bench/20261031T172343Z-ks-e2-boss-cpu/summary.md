# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / cpu x6 threads / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 2.398 | 2.428 | 0.007 | 1.644 | 0.002 | 4.646 | 119.9 |
| 80001 | 3 | 4.987 | 5.072 | 0.023 | 2.618 | 0.002 | 9.190 | 62.3 |

fit: gpu p50 = 1.535 ms + 43.16 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 350703, for 8 ms (half budget): 149807
cpu fit: cpu p50 = 1.319 ms + 16.24 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | cpu | 6 | flow | mandala | 0.034 | 1 | 1 | 1.535 | 43.16 | 1.000 | 149807 | 1.319 | 16.24 |
