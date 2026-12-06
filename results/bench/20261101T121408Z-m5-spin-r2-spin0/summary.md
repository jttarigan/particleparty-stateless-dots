# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 1.040 | 2.651 | 0.713 | 0.126 | 0.003 | 1.860 | 52.0 |
| 40001 | 3 | 0.585 | 2.157 | 0.012 | 0.163 | 0.003 | 1.167 | 14.6 |
| 80001 | 3 | 1.310 | 2.089 | 1.633 | 0.171 | 0.003 | 1.902 | 16.4 |
| 102401 | 3 | 3.000 | 4.405 | 0.219 | 0.274 | 0.005 | 3.941 | 29.3 |

fit: gpu p50 = 0.090 ms + 23.00 ns/dot x dots (R^2 0.666); dots for a 16.7 ms frame alone: 720797, for 8 ms (half budget): 343888
cpu fit: cpu p50 = 0.092 ms + 1.51 ns/dot x dots (R^2 0.781)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.090 | 23.00 | 0.666 | 343888 | 0.092 | 1.51 |
