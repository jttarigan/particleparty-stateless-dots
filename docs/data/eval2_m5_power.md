# Effective clocks and power per sweep window

Source: `results/bench/20261025T001203Z-m5-e2-power/powermetrics.plist` (3000 samples, 500 ms) and `windows.csv`. Medians over the samples inside
each window (which includes app launches and warm-ups). act = summed core activity (1.0 = one core busy),
MHz = activity-weighted frequency of that cluster's cores, GPU act = share of the sample the GPU was clocked up.

| window | samples | S act | S MHz | E act | E MHz | GPU MHz | GPU act | CPU mW | GPU mW | combined mW |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| m5-e2-flow-stateless | 132 | 0.33 | 4237 | 0.71 | 1093 | 1577 | 1.00 | 2095 | 9647 | 11475 |
| m5-e2-flow-compute | 136 | 0.33 | 4219 | 0.73 | 1091 | 1577 | 1.00 | 2096 | 8965 | 10926 |
| m5-e2-flow-cpu | 138 | 1.32 | 3852 | 1.05 | 2803 | 1523 | 1.00 | 6769 | 7296 | 14121 |
| m5-e2-boss-stateless | 21 | 0.35 | 4026 | 0.70 | 1117 | 1578 | 1.00 | 1973 | 9632 | 11369 |
| m5-e2-assemble-compute | 19 | 0.34 | 4121 | 0.81 | 1126 | 1578 | 1.00 | 2097 | 8937 | 10965 |
| m5-e2-death-compute | 20 | 0.35 | 4095 | 0.69 | 1098 | 1578 | 1.00 | 1988 | 8341 | 10436 |
| m5-e2-boss-compute | 22 | 0.35 | 4073 | 0.72 | 1104 | 1577 | 1.00 | 1949 | 8966 | 10626 |
| m5-e2-assemble-cpu | 20 | 1.20 | 3870 | 1.09 | 2784 | 1577 | 1.00 | 6923 | 6947 | 14997 |
| m5-e2-death-cpu | 19 | 1.25 | 3921 | 1.26 | 2675 | 1578 | 1.00 | 7558 | 6721 | 14707 |
| m5-e2-assemble-stateless | 20 | 0.31 | 4036 | 0.75 | 1112 | 1577 | 1.00 | 1973 | 9148 | 11055 |
| m5-e2-boss-cpu | 21 | 1.36 | 3911 | 1.38 | 2846 | 1578 | 1.00 | 8128 | 6234 | 15622 |
| m5-e2-death-stateless | 19 | 0.31 | 4053 | 0.70 | 1089 | 1578 | 1.00 | 1823 | 9301 | 10996 |
| m5-e2-flow-cpu1 | 160 | 0.76 | 4420 | 0.61 | 1080 | 1502 | 0.84 | 5918 | 3383 | 9240 |
