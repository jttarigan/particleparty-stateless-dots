# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.496 | 1.503 | 0.001 | 1.708 | 0.012 | 4.588 | 747.4 |
| 5001 | 3 | 1.566 | 1.578 | 0.001 | 1.702 | 0.004 | 4.310 | 313.2 |
| 10001 | 3 | 1.710 | 1.717 | 0.001 | 2.195 | 0.003 | 5.088 | 171.0 |
| 20001 | 3 | 2.131 | 2.153 | 0.005 | 2.916 | 0.002 | 5.935 | 106.6 |
| 40001 | 3 | 3.068 | 3.086 | 0.003 | 3.992 | 0.002 | 7.966 | 76.7 |
| 80001 | 3 | 4.867 | 4.891 | 0.002 | 7.901 | 0.004 | 13.858 | 60.8 |
| 102401 | 3 | 5.841 | 5.866 | 0.003 | 10.083 | 0.004 | 17.059 | 57.0 |

fit: gpu p50 = 1.321 ms + 44.08 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 348219, for 8 ms (half budget): 151528
cpu fit: cpu p50 = 1.257 ms + 83.63 ns/dot x dots (R^2 0.992)

## iPad8,5 / Apple A12X GPU / 1.0 (1) release / cpu x1 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.958 | 4.259 | 0.002 | 1.950 | 0.010 | 6.056 | 1478.2 |
| 5001 | 3 | 3.088 | 3.110 | 0.007 | 2.387 | 0.011 | 6.638 | 617.5 |
| 10001 | 3 | 3.381 | 3.408 | 0.007 | 3.111 | 0.004 | 7.318 | 338.1 |
| 20001 | 3 | 3.766 | 3.954 | 0.153 | 3.770 | 0.003 | 8.499 | 188.3 |
| 40001 | 3 | 4.841 | 4.899 | 0.027 | 4.064 | 0.002 | 9.951 | 121.0 |
| 80001 | 3 | 6.676 | 6.740 | 0.003 | 7.963 | 0.004 | 15.744 | 83.4 |
| 102401 | 3 | 7.646 | 7.726 | 0.011 | 10.177 | 0.004 | 18.484 | 74.7 |

fit: gpu p50 = 2.880 ms + 47.02 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 293285, for 8 ms (half budget): 108894
cpu fit: cpu p50 = 1.915 ms + 77.17 ns/dot x dots (R^2 0.977)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPad8,5 | Apple A12X GPU | cpu | 1 | flow | ring | 0.034 | 1 | 0 | 1.321 | 44.08 | 0.999 | 151528 | 1.257 | 83.63 |
| iPad8,5 | Apple A12X GPU | cpu | 1 | flow | ring | 0.034 | 1 | 1 | 2.880 | 47.02 | 0.999 | 108894 | 1.915 | 77.17 |
