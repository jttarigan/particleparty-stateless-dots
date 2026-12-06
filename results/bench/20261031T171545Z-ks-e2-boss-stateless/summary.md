# Bench summary (6 runs)

gpuMs = isolated GPU time of one frame (inflight 1) or per-command-buffer time under pipelining (inflight 3, inflated);
wall = ms per frame including CPU and synchronisation. Medians over repeats; the fit is gpuP50 = fixed + slope * dots.

## iPhone18,2 / Apple A19 Pro GPU / 1.0 (1) release / stateless / phase flow / mandala x101 / dotSize 0.034 / res 1 @ 1170x2532 / bloom 1 / inflight 1

| dots | reps | gpu p50 ms | gpu p95 ms | spread p50 | cpu p50 ms | sim p50 ms | wall ms/frame | ns/dot (p50) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20001 | 3 | 0.869 | 2.472 | 0.234 | 0.344 | 0.003 | 1.891 | 43.4 |
| 80001 | 3 | 1.302 | 1.391 | 0.004 | 0.346 | 0.003 | 1.894 | 16.3 |

fit: gpu p50 = 0.724 ms + 7.22 ns/dot x dots (R^2 1.000); dots for a 16.7 ms frame alone: 2208532, for 8 ms (half budget): 1007701
cpu fit: cpu p50 = 0.344 ms + 0.03 ns/dot x dots (R^2 1.000)

## Cost model per configuration

| device | gpu | method | threads | phase | shape | dotSize | res | bloom | fixed ms | ns/dot | R^2 | dots @ 8 ms | cpu fixed ms | cpu ns/dot |
|---|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| iPhone18,2 | Apple A19 Pro GPU | stateless | 0 | flow | mandala | 0.034 | 1 | 1 | 0.724 | 7.22 | 1.000 | 1007701 | 0.344 | 0.03 |
