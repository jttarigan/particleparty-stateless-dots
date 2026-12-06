# Bench summary (8 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase flow / ring x1001 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 6.707 | 6.882 | 0.013 | 0.651 | 0.060 | 8.324 | 167.7 |

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 6.266 | 6.408 | 0.008 | 0.604 | 0.005 | 7.800 | 156.7 |

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase flow / ring x401 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 6.538 | 6.678 | 0.031 | 0.685 | 0.021 | 8.175 | 163.5 |

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / stateless / phase flow / ring x41 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 40001 | 2 | 6.143 | 6.348 | 0.002 | 0.599 | 0.003 | 7.634 | 153.6 |

