# Evaluation 4: sensitivity of the legibility scores

Source: `results/legibility/20261027T034609Z-sens` (`tools/legibility/sensitivity.py`, dot size 0.034, steady state at tick 240, seeds 1-3; tables by `tools/legibility/sens_analyse.py`). Legible = recognised >= 0.9 and IoU >= 0.6; defaults sigma 0.06 x scale, tau 0.35. Fewest dots: first of 8, 16, ..., 1024 that meets the criterion (one step = 2x dots); '>1024' = never.

Determinism: 2784 stateless enemies also in `results/legibility/20261026T022425Z`; largest IoU difference 0.00e+00.

## Fewest dots recognised, by blur width

Recognition depends on sigma only (the matcher correlates blurred images; tau is not used).

| shape | scale | sigma 0.03 | sigma 0.045 | sigma 0.06 | sigma 0.09 | sigma 0.12 |
|---|---:|---:|---:|---:|---:|---:|
| crab | 2.1 | 8 | 8 | 8 | 8 | 8 |
| cross | 0.6 | 16 | 32 | 32 | 32 | 32 |
| cross | 0.9 | 8 | 8 | 16 | 16 | 32 |
| dart | 0.6 | 64 | 64 | 64 | 64 | 64 |
| dart | 0.9 | 32 | 64 | 64 | 64 | 64 |
| diamond | 0.6 | 32 | 32 | 32 | 32 | 32 |
| diamond | 0.9 | 32 | 32 | 32 | 32 | 32 |
| disc | 0.6 | 32 | 32 | 32 | 64 | 64 |
| disc | 0.9 | 32 | 32 | 64 | 64 | 64 |
| mandala | 2.1 | 64 | 128 | 128 | 128 | 256 |
| ring | 0.6 | 8 | 8 | 8 | 8 | 8 |
| ring | 0.9 | 8 | 8 | 8 | 8 | 8 |
| square | 0.6 | 32 | 32 | 32 | 32 | 32 |
| square | 0.9 | 32 | 32 | 32 | 32 | 32 |
| tri | 0.6 | 16 | 16 | 16 | 32 | 64 |
| tri | 0.9 | 16 | 16 | 16 | 32 | 32 |

## Fewest dots legible, one choice changed at a time

| shape | scale | default | sigma 0.03 | sigma 0.045 | sigma 0.09 | sigma 0.12 | tau 0.25 | tau 0.5 | IoU >= 0.5 | IoU >= 0.7 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| crab | 2.1 | 512 | 512 | 512 | 256 | 256 | 256 | 1024 | 256 | 512 |
| cross | 0.6 | 64 | 128 | 64 | 64 | 32 | 64 | 128 | 64 | 128 |
| cross | 0.9 | 128 | 128 | 128 | 64 | 64 | 64 | 128 | 64 | 128 |
| dart | 0.6 | 64 | 128 | 64 | 64 | 64 | 64 | 128 | 64 | 64 |
| dart | 0.9 | 64 | 128 | 128 | 64 | 64 | 64 | 128 | 64 | 128 |
| diamond | 0.6 | 64 | 128 | 64 | 64 | 32 | 32 | 128 | 64 | 128 |
| diamond | 0.9 | 128 | 128 | 128 | 64 | 64 | 64 | 256 | 64 | 128 |
| disc | 0.6 | 64 | 128 | 128 | 64 | 64 | 64 | 128 | 64 | 128 |
| disc | 0.9 | 128 | 256 | 128 | 64 | 64 | 64 | 256 | 128 | 128 |
| mandala | 2.1 | 1024 | 1024 | 1024 | 512 | 512 | 256 | >1024 | 512 | 1024 |
| ring | 0.6 | 64 | 128 | 64 | 64 | 64 | 64 | 128 | 64 | 128 |
| ring | 0.9 | 128 | 128 | 128 | 64 | 64 | 64 | 128 | 64 | 128 |
| square | 0.6 | 64 | 128 | 64 | 64 | 32 | 32 | 128 | 32 | 64 |
| square | 0.9 | 64 | 128 | 128 | 64 | 64 | 64 | 128 | 64 | 128 |
| tri | 0.6 | 64 | 64 | 64 | 32 | 64 | 32 | 64 | 32 | 64 |
| tri | 0.9 | 64 | 128 | 64 | 64 | 32 | 64 | 128 | 64 | 128 |

Shift of the legible minimum from the default, in doubling steps (shapes x scales):

| change | -2 or less | -1 | 0 | +1 | +2 or more | never legible |
|---|---:|---:|---:|---:|---:|---:|
| sigma 0.03 | 0 | 0 | 6 | 10 | 0 | 0 |
| sigma 0.045 | 0 | 0 | 13 | 3 | 0 | 0 |
| sigma 0.09 | 0 | 7 | 9 | 0 | 0 | 0 |
| sigma 0.12 | 0 | 10 | 6 | 0 | 0 | 0 |
| tau 0.25 | 1 | 8 | 7 | 0 | 0 | 0 |
| tau 0.5 | 0 | 0 | 3 | 12 | 0 | 1 |
| IoU >= 0.5 | 0 | 7 | 9 | 0 | 0 | 0 |
| IoU >= 0.7 | 0 | 0 | 9 | 7 | 0 | 0 |

## Time to recognised after spawn (s), by blur width

Henchmen 128 dots at scale 0.75, bosses 512 dots at 2.1; first capture (every 0.2 s) with recognised >= 0.9.

| shape | sigma 0.03 | sigma 0.045 | sigma 0.06 | sigma 0.09 | sigma 0.12 |
|---|---:|---:|---:|---:|---:|
| crab | 0.2 | 0.2 | 0.2 | 0.2 | 0.2 |
| cross | 1.6 | 1.6 | 1.6 | 1.6 | 1.6 |
| dart | 2.2 | 2.2 | 2.2 | 2.0 | 1.6 |
| diamond | 1.8 | 1.8 | 1.8 | 1.8 | 2.0 |
| disc | 1.6 | 1.6 | 1.6 | 1.6 | 1.8 |
| mandala | 1.2 | 1.2 | 1.2 | 1.2 | 1.6 |
| ring | 1.2 | 1.2 | 1.2 | 1.2 | 1.2 |
| square | 1.8 | 1.8 | 1.8 | 2.2 | 2.6 |
| tri | 1.2 | 1.2 | 1.4 | 1.6 | 1.6 |

## Methods at the defaults

Same scenes and seeds; the baselines integrate a spring toward the same track point (evaluation 2).

| shape | scale | stateless: recognised / legible | cpu: recognised / legible | compute: recognised / legible | stateless: IoU at 128 | cpu: IoU at 128 | compute: IoU at 128 |
|---|---:|---:|---:|---:|---:|---:|---:|
| crab | 2.1 | 8 / 512 | 8 / 256 | 8 / 256 | 0.439 | 0.460 | 0.460 |
| cross | 0.6 | 32 / 64 | 32 / 64 | 32 / 64 | 0.801 | 0.791 | 0.791 |
| cross | 0.9 | 16 / 128 | 16 / 128 | 16 / 128 | 0.761 | 0.741 | 0.741 |
| dart | 0.6 | 64 / 64 | 32 / 64 | 32 / 64 | 0.796 | 0.793 | 0.793 |
| dart | 0.9 | 64 / 64 | 32 / 64 | 32 / 64 | 0.758 | 0.751 | 0.751 |
| diamond | 0.6 | 32 / 64 | 32 / 64 | 32 / 64 | 0.806 | 0.800 | 0.800 |
| diamond | 0.9 | 32 / 128 | 32 / 128 | 32 / 128 | 0.744 | 0.728 | 0.728 |
| disc | 0.6 | 32 / 64 | 32 / 64 | 32 / 64 | 0.834 | 0.831 | 0.831 |
| disc | 0.9 | 64 / 128 | 64 / 128 | 64 / 128 | 0.713 | 0.707 | 0.707 |
| mandala | 2.1 | 128 / 1024 | 128 / 1024 | 128 / 1024 | 0.368 | 0.362 | 0.362 |
| ring | 0.6 | 8 / 64 | 8 / 64 | 8 / 64 | 0.819 | 0.817 | 0.817 |
| ring | 0.9 | 8 / 128 | 8 / 128 | 8 / 128 | 0.777 | 0.769 | 0.769 |
| square | 0.6 | 32 / 64 | 32 / 64 | 32 / 64 | 0.842 | 0.827 | 0.827 |
| square | 0.9 | 32 / 64 | 32 / 128 | 32 / 128 | 0.789 | 0.767 | 0.767 |
| tri | 0.6 | 16 / 64 | 16 / 64 | 16 / 64 | 0.879 | 0.877 | 0.877 |
| tri | 0.9 | 16 / 64 | 16 / 64 | 16 / 64 | 0.832 | 0.822 | 0.822 |

| shape | stateless: time to recognised (s) | cpu: time to recognised (s) | compute: time to recognised (s) |
|---|---:|---:|---:|
| crab | 0.2 | 1.0 | 1.0 |
| cross | 1.6 | 1.4 | 1.4 |
| dart | 2.2 | 1.6 | 1.6 |
| diamond | 1.8 | 1.6 | 1.6 |
| disc | 1.6 | 1.6 | 1.6 |
| mandala | 1.2 | 1.0 | 1.0 |
| ring | 1.2 | 1.2 | 1.2 |
| square | 1.8 | 1.6 | 1.6 |
| tri | 1.4 | 1.4 | 1.4 |
