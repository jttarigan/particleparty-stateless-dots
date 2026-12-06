# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / stateless / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 5.826 | 6.030 | 0.150 | 1.058 | 0.021 | 6.890 | 272.4 |
| 81387 | 3 | 6.737 | 7.764 | 0.071 | 1.108 | 0.022 | 9.006 | 82.8 |

fit: gpu p50 = 5.501 ms + 15.19 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 735525, for 8 ms (half budget): 164567
cpu fit: cpu p50 = 1.040 ms + 0.83 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | stateless | 0 | death | ring | 0.034 | 1 | 1 | 5.501 | 15.19 | 1.000 | 164567 | 1.040 | 0.83 |
