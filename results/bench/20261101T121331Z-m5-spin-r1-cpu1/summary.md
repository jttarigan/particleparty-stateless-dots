# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.396 | 0.703 | 0.000 | 0.890 | 0.001 | 1.527 | 19.8 |
| 40001 | 3 | 0.798 | 1.008 | 0.008 | 1.787 | 0.001 | 2.920 | 20.0 |
| 80001 | 3 | 1.126 | 3.834 | 0.004 | 3.537 | 0.002 | 5.388 | 14.1 |
| 102401 | 3 | 1.280 | 4.981 | 0.013 | 4.510 | 0.001 | 6.725 | 12.5 |

fit: gpu p50 = 0.282 ms + 10.20 ns/dot x dots (R^2 0.950); dots for a 16.7 ms frame alone: 1606928, for 8 ms (half budget): 756783
cpu fit: cpu p50 = 0.021 ms + 43.89 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 0.282 | 10.20 | 0.950 | 756783 | 0.021 | 43.89 |
