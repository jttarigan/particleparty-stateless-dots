# Bench summary (4 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 2 | 6.251 | 6.568 | 0.042 | 0.603 | 0.009 | 7.731 | 292.3 |
| 81387 | 2 | 15.015 | 15.698 | 0.134 | 0.618 | 0.010 | 16.124 | 184.5 |

fit: gpu p50 = 3.128 ms + 146.06 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 92718, for 8 ms (half budget): 33358

## Cost model per configuration

| device | gpu | phase | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | death | 0.034 | 1 | 1 | 3.128 | 146.06 | 1.000 | 33358 |
