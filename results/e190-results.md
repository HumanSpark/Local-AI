<!--
# File: results/e190-results.md
# Purpose: Results of E190 - Halogen 0.21.0 (draft head drafter-r2-ht4) against production's 0.18.23, speed only.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Scores results/e190-prereg.md (frozen 60955b3a, before any call) from raw-r{1,2}/{HS,H21}/speed.json
# `summary` blocks. Ran 2026-12-01 03:48-04:03Z, kernel 7.0.0-44-generic, two rounds in swapped order (r1 HS then
# H21, r2 H21 then HS). Raw banked in ab0b863d, 5afc4bd2, 31519ea1, 09688f8f.
-->

# E190 RESULTS - Halogen 0.21: short answers about a fifth faster, long context level, prefill unclear

## In plain English

**Corrected 2026-12-01:** the "22% faster" short-answer figure below is unconfirmed. It rests on one request per
engine per run; see the Correction section below and the three-round repeat in results/e194-results.md.

Production's engine is Halogen 0.18.23. Its maker has since shipped 0.21.0 with a new "draft head", a small helper
that guesses ahead so the main model can confirm several words at once. On the same model and the same tests,
0.21 answered short questions 22% faster, a gap bigger than the difference between our two repeat runs. At 32K
context it decoded at the same speed. Reading a long prompt (prefill) came out 7% slower on average, which misses
the line we set in advance, but the repeat runs of that test differed from each other by more than the gap, so we
cannot say whether prefill really got slower. This is speed only: switching production needs a quality check and
the owner's OK.

## Results (tokens per second; r1 / r2, mean)

| Block, field | HS 0.18.23 (production) | H21 0.21.0 | H21 / HS | Gap vs repeat spread |
|---|---|---|---|---|
| D1500 decode | 52.13 / 55.84, **53.98** | 69.63 / 62.27, **65.95** | **1.222** | +11.97 vs 7.36 |
| P8K decode | 52.06 / 44.39, 48.23 | 52.01 / 58.35, 55.18 | 1.144 | +6.95 vs 7.67 |
| P32K decode | 47.71 / 47.87, **47.79** | 47.61 / 49.13, **48.37** | **1.012** | +0.58 vs 1.52 |
| D1500 prefill | 887.9 / 1075.0, 981.5 | 1139.6 / 1025.3, 1082.5 | 1.103 | +101 vs 187 |
| P8K prefill | 718.7 / 1470.2, 1094.5 | 1303.6 / 1531.9, 1417.8 | 1.295 | +323 vs 752 |
| P32K prefill | 1145.8 / 1273.7, **1209.8** | 1040.0 / 1213.3, **1126.7** | **0.931** | -83 vs 173 |

Spread = the larger of the two arms' r1-r2 differences (the prereg's spread rule).

## Correction (2026-12-01 09:25Z): the short-answer figure rests on two requests per engine

The D1500 block in `tools/e163_speed.py` is ONE request per run (`spread.D1500.decode_tps.n` = 1), so the 22% is
two single requests per arm, one per round. The prereg's spread rule compared it against the r1-r2 difference of
those same single requests, which cannot see single-request noise. E194 round 1 (same engines, 08:53-09:02Z) shows
how large that noise is: one D1500 request at 6.9 tok/s on 0.18 and one P8K repeat at 8.1 tok/s on 0.21, against
50-65 for their neighbours. P1 is still HELD as preregistered, but "22% faster" is NOT an established result; treat
it as unconfirmed until E194 (3 rounds) is scored. The P8K/P32K decode figures (3 requests each) are steadier.

## Predictions

1. **P1 short answers faster** (D1500 decode mean ratio >= 1.05 AND gap > spread): 1.222, gap 11.97 > 7.36.
   **HELD.**
2. **P2 no long-context regression** (P32K decode ratio >= 0.97): 1.012. **HELD.**
3. **P3 no prefill regression** (P32K prefill ratio >= 0.95): 0.931. **FALSIFIED as scored.** The repeat spread
   (173 tok/s) is twice the gap (83 tok/s), so this run cannot tell a real regression from noise.

## Conditions

- CPU neighbours: load average 25.6 over the 15 minutes ending 04:18Z (12 at the end). Prefill is the most
  CPU-sensitive block, and its r1-r2 differences (up to 752 tok/s at 8K on HS) are far wider than F15's +-1.5%.
- Short window: about 3 minutes of speed block per arm per round. n = 2 per arm.

## What it changes

- 0.21's draft head is a real speed gain on short answers. Decode at depth is unchanged.
- Before any production switch: a quieter prefill repeat (3+ rounds, CPU idle) to settle P3, and a quality check
  (the draft head must not change outputs: greedy parity or the E154 bank). The switch is the owner's decision.
