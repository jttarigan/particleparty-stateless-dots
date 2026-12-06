# N1 x6p compression check: proposed paper changes (NOT applied)

Data: docs/data/android/nck_x6p.md (series-20261205T124536Z-x6p-nck, 18/18 valid, 12-05 19:45-20:21 WIB; plugged,
100 % after a full charge, 35.5-36.6 °C, thermal 0; APK 4d1e6cbd; CC reuse CC-20261202-1). Not applied because the author
is editing the step 5 docx (paper/pd/draft_postRW_PD_20261205_1207.docx): apply after the import, on the author's order,
logged in Rewrite NOTES; the changed paragraphs then need an RW pass.

Findings
1. On the verified render path (compression off) the Mali-G615 result holds: stateless / compute 1.00-1.13 up to 20,001
   dots and 1.26 / 1.43 / 1.52 at 40,001 / 80,001 / 102,401 with bloom (1.48-1.53 over repeats at 102,401); 1.67 without
   bloom (1.47-1.74). Same session, default compression: 1.11 / 1.47 / 1.55 and 1.84. The paper's e2 numbers: 1.25 /
   1.45 / 1.67 and 1.81.
2. Compression off changes GPU frame times by 0.84-1.15x for the GPU methods (mixed sign); the cpu-x8 baseline frame is
   1.23-1.53x slower below 20,001 dots.
3. Session spread: the full-charge def arm falls between the two 11-28 sessions (stateless, bloom 1, 102,401 dots:
   10.40 ms vs e1 9.21 and e2 12.11; bloom 0: 9.73 vs 7.30 and 9.17). Charging alone does not explain the spread;
   reporting ranges stays right.

Proposed text
- 6.5, after "... and 1.81 times at 102,401 without bloom.": "A third session at full charge, with render-target
  compression disabled (the setting under which the phone's images were verified), gave the same picture: 1.00-1.13
  times up to 20,001 dots and 1.26, 1.43, and 1.52 times at 40,001, 80,001, and 102,401 dots with bloom (1.67 without)."
- 8 (Limitations), after "... with the battery charging during the slower session.": "A third session at full charge
  fell between the two (10.4 ms per stateless frame at 102,401 dots with bloom, against 9.2 and 12.1 ms), so charging
  alone does not explain the spread."
