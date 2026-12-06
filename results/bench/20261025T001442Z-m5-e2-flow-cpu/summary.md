# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.146 | 0.333 | 0.002 | 0.057 | 0.000 | 0.366 | 73.0 |
| 5001 | 3 | 0.155 | 0.372 | 0.001 | 0.099 | 0.000 | 0.420 | 31.0 |
| 10001 | 3 | 0.186 | 0.401 | 0.008 | 0.157 | 0.000 | 0.505 | 18.6 |
| 20001 | 3 | 0.249 | 0.473 | 0.008 | 0.231 | 0.001 | 0.663 | 12.5 |
| 40001 | 3 | 0.412 | 0.611 | 0.015 | 0.410 | 0.001 | 1.021 | 10.3 |
| 80001 | 3 | 0.726 | 0.944 | 0.032 | 0.654 | 0.001 | 1.632 | 9.1 |
| 102401 | 3 | 0.883 | 1.100 | 0.038 | 0.855 | 0.001 | 1.998 | 8.6 |

fit: gpu p50 = 0.115 ms + 7.52 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2200841, for 8 ms (half budget): 1048221
cpu fit: cpu p50 = 0.069 ms + 7.64 ns/dot x dots (R^2 0.995)

## Mac17,4 (arm64) / Apple M5 / 1.0 (1) release / cpu x10 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 0.262 | 0.491 | 0.004 | 0.083 | 0.000 | 0.525 | 130.7 |
| 5001 | 3 | 0.281 | 0.510 | 0.002 | 0.121 | 0.000 | 0.586 | 56.1 |
| 10001 | 3 | 0.329 | 0.532 | 0.008 | 0.175 | 0.000 | 0.682 | 32.9 |
| 20001 | 3 | 0.408 | 0.628 | 0.011 | 0.258 | 0.001 | 0.871 | 20.4 |
| 40001 | 3 | 0.578 | 0.789 | 0.021 | 0.447 | 0.001 | 1.242 | 14.4 |
| 80001 | 3 | 0.899 | 1.112 | 0.033 | 0.684 | 0.001 | 1.841 | 11.2 |
| 102401 | 3 | 1.059 | 1.270 | 0.040 | 0.845 | 0.001 | 2.184 | 10.3 |

fit: gpu p50 = 0.248 ms + 8.03 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 2046212, for 8 ms (half budget): 965943
cpu fit: cpu p50 = 0.097 ms + 7.45 ns/dot x dots (R^2 0.992)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | flow | ring | 0.034 | 1 | 0 | 0.115 | 7.52 | 0.999 | 1048221 | 0.069 | 7.64 |
| Mac17,4 (arm64) | Apple M5 | cpu | 10 | flow | ring | 0.034 | 1 | 1 | 0.248 | 8.03 | 0.999 | 965943 | 0.097 | 7.45 |
