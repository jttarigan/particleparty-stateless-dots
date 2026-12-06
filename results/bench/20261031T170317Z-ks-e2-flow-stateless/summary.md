# Bench summary (42 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 0 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.012 | 1.014 | 0.001 | 0.148 | 0.003 | 1.561 | 506.0 |
| 5001 | 3 | 1.060 | 1.061 | 0.010 | 0.149 | 0.003 | 1.603 | 211.9 |
| 10001 | 3 | 1.159 | 1.164 | 0.001 | 0.147 | 0.003 | 1.707 | 115.9 |
| 20001 | 3 | 1.320 | 1.568 | 0.261 | 0.147 | 0.003 | 1.865 | 66.0 |
| 40001 | 3 | 1.271 | 1.302 | 0.009 | 0.150 | 0.003 | 1.681 | 31.8 |
| 80001 | 3 | 1.039 | 1.071 | 0.040 | 0.147 | 0.003 | 1.426 | 13.0 |
| 102401 | 3 | 1.279 | 1.332 | 0.002 | 0.147 | 0.003 | 1.668 | 12.5 |

fit: gpu p50 = 1.129 ms + 0.91 ns/dot x dots (R^2 0.080); dots for a 16.7 ms frame alone: 16999575, for 8 ms (half budget): 7515792
cpu fit: cpu p50 = 0.148 ms + -0.01 ns/dot x dots (R^2 0.102)

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / ring x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2001 | 3 | 1.500 | 1.772 | 1.295 | 0.339 | 0.003 | 1.806 | 749.7 |
| 5001 | 3 | 1.827 | 1.834 | 0.002 | 0.344 | 0.003 | 2.573 | 365.2 |
| 10001 | 3 | 1.960 | 1.982 | 0.043 | 0.345 | 0.003 | 2.596 | 196.0 |
| 20001 | 3 | 1.644 | 2.192 | 0.014 | 0.347 | 0.003 | 2.499 | 82.2 |
| 40001 | 3 | 1.456 | 1.776 | 0.008 | 0.347 | 0.003 | 2.164 | 36.4 |
| 80001 | 3 | 1.247 | 1.532 | 0.124 | 0.347 | 0.003 | 1.912 | 15.6 |
| 102401 | 3 | 1.466 | 1.530 | 0.042 | 0.346 | 0.003 | 2.057 | 14.3 |

fit: gpu p50 = 1.738 ms + -4.10 ns/dot x dots (R^2 0.446); dots for a 16.7 ms frame alone: n/a, for 8 ms (half budget): n/a
cpu fit: cpu p50 = 0.344 ms + 0.04 ns/dot x dots (R^2 0.322)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.034 | 1 | 0 | 1.129 | 0.91 | 0.080 | 7515792 | 0.148 | -0.01 |
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | ring | 0.034 | 1 | 1 | 1.738 | -4.10 | 0.446 | n/a | 0.344 | 0.04 |
