# Effective clocks and power per sweep window

Source: `results/bench/20261101T121044Z-m5-spin-power/powermetrics.plist` (9000 samples, mean spacing 300 ms over the capture) and `windows.csv`. Medians over the samples inside
each window (which includes app launches and warm-ups). act = summed core activity (1.0 = one core busy),
MHz = activity-weighted frequency of that cluster's cores, GPU act = share of the sample the GPU was clocked up.

| window | samples | S act | S MHz | E act | E MHz | GPU MHz | GPU act | CPU mW | GPU mW | combined mW |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| m5-spin-r1-spin0 | 188 | 0.14 | 1915 | 1.19 | 1796 | 576 | 1.00 | 1038 | 1530 | 3180 |
| m5-spin-r1-spin1000 | 186 | 0.69 | 4374 | 0.48 | 1118 | 1578 | 1.00 | 2858 | 5588 | 8454 |
| m5-spin-r1-spin2500 | 195 | 0.77 | 4423 | 0.45 | 1120 | 1223 | 0.41 | 3118 | 2281 | 5742 |
| m5-spin-r1-spin4500 | 279 | 0.82 | 4436 | 0.42 | 1113 | 833 | 0.36 | 3185 | 1265 | 4535 |
| m5-spin-r1-cpu | 194 | 1.41 | 3839 | 1.83 | 2836 | 1421 | 1.00 | 7826 | 5628 | 13628 |
| m5-spin-r1-cpu1 | 250 | 0.78 | 4433 | 1.45 | 1109 | 1211 | 0.44 | 6008 | 2121 | 8490 |
| m5-spin-r2-spin0 | 178 | 0.00 | 1806 | 2.03 | 1433 | 579 | 1.00 | 674 | 1526 | 2397 |
| m5-spin-r2-spin1000 | 204 | 0.69 | 4379 | 1.48 | 1095 | 1578 | 1.00 | 3042 | 5223 | 8496 |
| m5-spin-r2-spin2500 | 195 | 0.77 | 4425 | 1.49 | 1112 | 1240 | 0.40 | 3351 | 2317 | 5889 |
| m5-spin-r2-spin4500 | 279 | 0.82 | 4436 | 1.12 | 1111 | 761 | 0.30 | 3345 | 949 | 4419 |
| m5-spin-r2-cpu | 185 | 1.42 | 3856 | 2.24 | 2809 | 1446 | 1.00 | 9196 | 5459 | 14320 |
| m5-spin-r2-cpu1 | 250 | 0.78 | 4432 | 1.14 | 1101 | 1173 | 0.36 | 5899 | 1804 | 7940 |
