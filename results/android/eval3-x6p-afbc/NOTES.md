# x6p afbc repro, 11-29 16:00-16:37 WIB (diagnosis only, not paper data)

Series `series-*-x6p-afbc` (CC-20261129-1; diagnostic validation APK android/build-diag 48bd08c9...; x6p on a POWERBANK,
battery 100 %, thermal 0; COOL_S 15). 72/72 launches ok. Mac: 140 W, full wake.

| arm | compression | corrupt (> 0.1 % px diff > 2) |
|---|---|---|
| orig (as 11-28) | driver default (flags 0x0) | 0/27 |
| comp (+ report) | driver default (flags 0x0 on cap/hdr/half/qa/qb) | 1/9 (cross d32 r0, 0.676 % px, 16:07 WIB) |
| sync (+ sync validation) | driver default | 0/9 |
| nocomp | DISABLED (flags 0x4 on all 5 targets, driver honoured it) | 0/27 |

- Validation errors 0 in all 72, including 9 with synchronization validation (no messages at all): no app sync hazard found.
- Not shape-deterministic: on 11-28 diamond d32/d128/d512, cross d32/d512, dart d512 failed (6/27 in ~6 min);
  today the same configs ran 3-4x each with compression on and failed once. Intermittent; rate today 1/45
  compression-on vs 0/27 off (no statistical evidence for or against the AFBC path: Fisher p ~ 1).
- Reading: intermittent render/readback corruption on Mali-G615 (r44p1), not reproduced by validation; consistent
  with a driver/hardware-level fault on compressed targets, not proven. stateHash equal everywhere (sim unaffected).
- Logging bug (all chain*.sh): `echo "[$(wib)] ... exit $?"` prints the status of `$(wib)`, not of the command;
  launches.csv / status_final.txt are the truth (e.g. this eval3 returned FAIL).
