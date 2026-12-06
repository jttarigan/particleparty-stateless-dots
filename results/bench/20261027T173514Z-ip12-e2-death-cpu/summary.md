# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / cpu x6 threads / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 5.155 | 6.297 | 0.085 | 2.298 | 0.009 | 8.389 | 241.0 |
| 81387 | 3 | 11.651 | 12.528 | 0.055 | 3.488 | 0.004 | 17.843 | 143.2 |

fit: gpu p50 = 2.840 ms + 108.26 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 127749, for 8 ms (half budget): 47664
cpu fit: cpu p50 = 1.874 ms + 19.83 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | cpu | 6 | death | ring | 0.034 | 1 | 1 | 2.840 | 108.26 | 1.000 | 47664 | 1.874 | 19.83 |
