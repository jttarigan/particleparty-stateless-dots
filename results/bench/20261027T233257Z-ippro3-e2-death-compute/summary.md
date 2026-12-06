# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / compute / phase death / ring x200 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 21387 | 3 | 4.423 | 5.024 | 0.120 | 1.203 | 0.019 | 5.962 | 206.8 |
| 81387 | 3 | 6.392 | 8.687 | 0.249 | 1.303 | 0.024 | 8.983 | 78.5 |

fit: gpu p50 = 3.721 ms + 32.81 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 394651, for 8 ms (half budget): 130402
cpu fit: cpu p50 = 1.168 ms + 1.67 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | compute | 0 | death | ring | 0.034 | 1 | 1 | 3.721 | 32.81 | 1.000 | 130402 | 1.168 | 1.67 |
