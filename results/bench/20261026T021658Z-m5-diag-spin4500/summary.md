# Bench summary (12 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 1.475 | 1.889 | 0.003 | 0.068 | 0.001 | 6.444 | 73.8 |
| 40001 | 3 | 1.997 | 2.265 | 0.004 | 0.069 | 0.001 | 6.953 | 49.9 |
| 80001 | 3 | 3.104 | 3.392 | 0.010 | 0.072 | 0.001 | 8.007 | 38.8 |
| 102401 | 3 | 3.627 | 4.093 | 1.566 | 0.068 | 0.001 | 8.220 | 35.4 |

fit: gpu p50 = 0.951 ms + 26.40 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 595484, for 8 ms (half budget): 267037
cpu fit: cpu p50 = 0.068 ms + 0.02 ns/dot x dots (R^2 0.150)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 0.951 | 26.40 | 0.999 | 267037 | 0.068 | 0.02 |
