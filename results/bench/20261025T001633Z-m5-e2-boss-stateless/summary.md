# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.439 | 0.652 | 0.001 | 0.067 | 0.001 | 0.722 | 21.9 |
| 80001 | 3 | 1.029 | 1.229 | 0.001 | 0.070 | 0.001 | 1.320 | 12.9 |

fit: gpu p50 = 0.242 ms + 9.83 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 1670641, for 8 ms (half budget): 788946
cpu fit: cpu p50 = 0.066 ms + 0.04 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | stateless | 0 | flow | mandala | 0.034 | 1 | 1 | 0.242 | 9.83 | 1.000 | 788946 | 0.066 | 0.04 |
