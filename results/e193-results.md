<!--
# File: results/e193-results.md
# Purpose: Results of E193 - CIRU Halo v1.7.1 with INT8 KV and the DFlash 2 drafter, against v1.6.0 (E186 IF).
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Scores results/e193-prereg.md (frozen 61b8f676) from raw{,-r2}/I17D/speed.json, results/e193/memory/
# score.json (tools/run_e170.py grade, as E186) and results/tool-use/E33-results-e193-I17D.json. Ran 2026-12-01
# 10:36-11:22Z, kernel 7.0.0-44-generic. Drafter incoai/Inkling-2-Mini-DFlash2 @ 4f9088ea (manifests/MANIFEST.md).
-->

# E193 RESULTS - 8-bit memory with the DFlash 2 drafter: short answers 25% faster, long ones 10% slower

## In plain English

CIRU's maker tested its new 8-bit memory only with the DFlash 2 drafter, so we ran exactly that pairing. It starts
and works. Short answers came out 25% faster than the previous version with its built-in drafter (90 against 72
tokens a second, both rounds within 0.2 of each other). At 32,000 tokens of context it writes 10% slower (48 against
53). Accuracy held or edged up: 16 of 20 memory updates exact (15 before) and tool use 0.898 (0.889). It uses 41% less
memory for its working cache. So the pairing is a real speed gain for short exchanges and a small loss on long ones.

## Results

| Measure | I17D (v1.7.1, INT8 KV, DFlash 2) | I17B (v1.7.1, BF16, DSpark; E192) | IF (v1.6.0, E186) |
|---|---|---|---|
| D1500 decode, r1 / r2, mean | 90.32 / 90.16, **90.24** | 71.69 | 72.29 |
| P8K decode, mean | 56.83 | 55.58 | - |
| P32K decode, r1 / r2, mean | 46.30 / 49.36, **47.83** | 52.75 | 53.06 |
| P32K prefill, mean | 1,931 | 1,993 | - |
| Memory updates exact | **16/20** (20 valid) | 15/20 | 15/20 |
| Memory extraction F1 | 0.966 (28/30 valid) | 0.983 | 0.983 |
| Tool use mean success | **0.898** (28 at 3/3) | 0.889 | 0.889 |
| KV pool | 12,348 MiB, 176,882 tokens | 20,992 MiB, 206,863 tokens | - |

## Predictions

1. **P1 starts and serves:** yes. **HELD.**
2. **P2 short answers faster** (D1500 mean >= 75.9): 90.24. **HELD.** One request per round (E190's correction
   applies), but the two rounds agree to 0.2 tok/s.
3. **P3 32K faster** (P32K decode mean >= 55.7): 47.83. **FALSIFIED**: 10% slower than v1.6.0.
4. **P4 memory accuracy kept** (>= 14/20): 16/20. **HELD.**
5. **P5 tool use kept** (>= 0.856): 0.898. **HELD.**

## What it changes

- Together with E191 and E192: v1.7.1's 8-bit memory works only with DFlash 2 on our launch; with it, short answers
  gain 25% and 32K decode loses 10%, at equal accuracy and 41% less KV memory (12.3 vs 21.0 GiB).
- The maker's "+21% at 170K tokens" is beyond our 32K tests; at 32K we see the opposite sign.
- Not a production switch (production is Halogen); relevant to anyone running Inkling on CIRU for short agent turns.
