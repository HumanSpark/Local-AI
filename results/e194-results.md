<!--
# File: results/e194-results.md
# Purpose: Results of E194 - Halogen 0.21 vs 0.18: three speed rounds and a temperature-0 same-answers check.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Scores results/e194-prereg.md (frozen 61b8f676) with amendment 1 (d7e6cbe2, declared before any call) from
# raw-r{1,2,3}/{HS,H21}/speed.json `summary` blocks and parity.jsonl (tools/greedy_parity.py --compare). Rounds
# 08:53, 09:16 and 09:25Z on 2026-12-01, kernel 7.0.0-44-generic; load average at each start in results/e194/load.log.
-->

# E194 RESULTS - Halogen 0.21: not slower anywhere, but it gives different answers

## In plain English

We repeated the Halogen 0.21 speed test three times, on a quieter machine, and checked whether 0.21 gives exactly
the same answers as production's 0.18 when randomness is switched off. Speed: 0.21 is not slower anywhere. It reads
long prompts about 14% faster at 32K and writes 13% faster at 8K. On short answers it looked faster again, but one
round had a stalled request that makes the difference unprovable on this data. Answers: each version repeats itself
word for word every time, yet the two versions agree on only 6 of 20 prompts. The differences are rewordings of
similar quality ("secretly marry" vs "fall deeply in love at a masked ball"), not errors, but they mean 0.21 is a
different engine in practice, so switching production needs a quality test first, not just a speed test.

## Results (tokens per second, `summary` per round; mean of 3 rounds)

| Block, field | HS 0.18.23 (production) r1/r2/r3, mean | H21 0.21.0 r1/r2/r3, mean | H21 / HS | Gap vs widest range |
|---|---|---|---|---|
| D1500 decode (1 request per round) | 6.9 / 61.4 / 61.0, 43.1 | 26.7 / 69.9 / 68.9, 55.2 | 1.280 | +12.0 vs 54.5 |
| P8K decode | 57.5 / 50.9 / 57.0, 55.2 | 59.4 / 63.9 / 63.4, 62.3 | 1.129 | +7.1 vs 6.6 |
| P32K decode | 54.8 / 52.0 / 55.0, 54.0 | 51.3 / 54.1 / 59.5, 55.0 | 1.019 | +1.0 vs 8.2 |
| P8K prefill | 1520 / 1275 / 1582, 1459 | 1244 / 1627 / 1743, 1538 | 1.054 | +79 vs 499 |
| **P32K prefill** | 1384 / 1215 / 1656, **1418** | 1295 / 1680 / 1865, **1613** | **1.137** | +195 vs 570 |

Same answers (exact text, 20 prompts, temperature 0, 256 tokens): H21 vs HS **6/20 in every round** (r1, r2, r3).
Control: HS against itself across rounds 20/20 (r1-r2, r1-r3, r2-r3); H21 against itself 20/20 likewise.

## Predictions

1. **P1 no prefill regression** (P32K prefill mean ratio >= 0.95): 1.137. **HELD**, and E190's 0.931 does not
   replicate.
2. **P2 short answers faster, replicated** (D1500 decode ratio >= 1.05 AND gap > widest range): 1.280, but gap 12.0
   < range 54.5. **FALSIFIED** by the spread rule. The range comes from round 1, where single requests on both
   engines stalled (6.9 and 26.7 tok/s). Exploratory, not preregistered: rounds 2-3 alone give 61.2 vs 69.4 (1.13,
   ranges under 1.0).
3. **P3 same answers** (H21 vs HS exact >= control - 2 = 18): 6/20. **FALSIFIED.** Both engines are deterministic
   (20/20 with themselves), so the difference is the engine, not noise.

## What the differences look like

14 mismatches, first divergence anywhere from character 0 to 618. All are wordings of similar quality: "average case"
vs "average lookup time", "delay" vs "delays", "Solar System" vs "solar system", a different haiku last line. One
changes length a lot: the regex prompt gets a 21-token code block from 0.18 and a 256-token explained answer from
0.21. Greedy speculative decoding should not change outputs by itself; the cause is likely the engine's different
arithmetic between versions. Not verified.

## Conditions

- Round 1 started at load 3.86 with a single nice-19 Blender CPU render still running (a 3D render job; it ended
  09:16Z); rounds 2-3 started at 3.79 and 3.23 with no other renders. Both stalled requests are in round 1.
- Gateway reload time, window close to production probe pass: r1 2.5 min (09:02:46-09:05:17), r2 1.4 min
  (09:23:58-09:25:20), r3 1.7 min (09:31:45-09:33:27). The 7.5 min reload at 07:35Z was a one-off.

## What it changes

- E190's prefill worry is gone: 0.21 is at least as fast as 0.18 everywhere measured, faster at 8K decode and 32K
  prefill.
- 0.21 changes answers. Before any production switch: the E154 bank and the tool-use suite on H21, scored against
  production. The switch is the owner's decision.
- The speed block's single D1500 request is too thin for short-answer claims; a future speed tool should repeat it.
