# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.688 | 1.696 | 0.007 | 0.761 | 0.006 | 3.267 | 843.5 |
| 5001 | 3 | 1.812 | 1.835 | 0.006 | 1.236 | 0.006 | 3.946 | 362.3 |
| 10001 | 3 | 1.959 | 1.974 | 0.005 | 1.377 | 0.005 | 4.357 | 195.9 |
| 20001 | 3 | 2.475 | 2.531 | 0.010 | 1.830 | 0.005 | 5.052 | 123.7 |
| 40001 | 3 | 3.855 | 3.983 | 0.019 | 2.068 | 0.002 | 6.748 | 96.4 |
| 80001 | 3 | 6.710 | 6.829 | 0.013 | 2.546 | 0.002 | 10.900 | 83.9 |
| 102401 | 3 | 8.315 | 8.405 | 0.010 | 2.955 | 0.003 | 13.682 | 81.2 |

fit: gpu p50 = 1.346 ms + 67.04 ns/dot x dots (R^2 0.996); dots for a 16.7 ms frame alone: 228563, for 8 ms (half budget): 99246
cpu fit: cpu p50 = 1.140 ms + 18.48 ns/dot x dots (R^2 0.908)

## iPhone13,2 / Apple A14 GPU / 1.0 (1) release / cpu x6 threads / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 2.995 | 3.273 | 0.010 | 1.071 | 0.006 | 4.934 | 1496.6 |
| 5001 | 3 | 3.085 | 3.104 | 0.008 | 1.567 | 0.006 | 5.580 | 616.9 |
| 10001 | 3 | 3.328 | 3.461 | 0.062 | 2.321 | 0.008 | 6.294 | 332.7 |
| 20001 | 3 | 4.076 | 4.199 | 0.025 | 2.018 | 0.006 | 6.944 | 203.8 |
| 40001 | 3 | 5.559 | 5.722 | 0.049 | 1.847 | 0.002 | 8.484 | 139.0 |
| 80001 | 3 | 8.399 | 8.558 | 0.036 | 2.385 | 0.003 | 12.854 | 105.0 |
| 102401 | 3 | 10.012 | 10.184 | 0.036 | 3.098 | 0.003 | 15.763 | 97.8 |

fit: gpu p50 = 2.718 ms + 71.03 ns/dot x dots (R^2 0.999); dots for a 16.7 ms frame alone: 196431, for 8 ms (half budget): 74362
cpu fit: cpu p50 = 1.550 ms + 13.32 ns/dot x dots (R^2 0.663)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone13,2 | Apple A14 GPU | cpu | 6 | flow | ring | 0.034 | 1 | 0 | 1.346 | 67.04 | 0.996 | 99246 | 1.140 | 18.48 |
| iPhone13,2 | Apple A14 GPU | cpu | 6 | flow | ring | 0.034 | 1 | 1 | 2.718 | 71.03 | 0.999 | 74362 | 1.550 | 13.32 |
