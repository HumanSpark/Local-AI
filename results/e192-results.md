<!--
# File: results/e192-results.md
# Purpose: Results of E192 - CIRU Halo v1.7.1 with 16-bit KV (--kv-bf16) against v1.6.0 (E186 IF), stock Inkling-2-Mini.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Scores results/e192-prereg.md (frozen 61b8f676) from raw{,-r2}/I17B/speed.json, results/e192/memory/
# score.json (tools/run_e170.py grade, as E186) and results/tool-use/E33-results-e192-I17B.json. Ran 2026-12-01
# 09:35-10:35Z, kernel 7.0.0-44-generic. Comparison: E186 IF (v1.6.0, same weights, flags, venv and fork commit).
-->

# E192 RESULTS - CIRU v1.7.1 without its 8-bit memory behaves like v1.6.0

## In plain English

CIRU v1.7.1 would not start with its new 8-bit memory and the drafter we use (E191). With the memory switched back to
16 bits it starts, and on our tests it is indistinguishable from the previous version: the same memory-job score, the
same tool-use score, and speed within 1%. Whatever else changed between v1.6.0 and v1.7.1 neither helps nor hurts at
our lengths; the 8-bit memory is the only change that matters.

## Results

| Measure | I17B (v1.7.1, BF16 KV) | IF (v1.6.0, E186) | Source |
|---|---|---|---|
| D1500 decode, r1 / r2, mean | 70.89 / 72.48, **71.69** | 72.29 | `summary.D1500.decode_tps` |
| P8K decode, mean | 55.58 | - | `summary.P8K.decode_tps` |
| P32K decode, r1 / r2, mean | 52.42 / 53.08, **52.75** | 53.06 | `summary.P32K.decode_tps` |
| P32K prefill, mean | 1,993 | - | `summary.P32K.prefill_tps` |
| Memory updates exact | **15/20** | 15/20 | `memory/score.json` `update.exact` |
| Memory extraction F1 | 0.983 | 0.983 | `extract.f1` |
| Tool use mean success | **0.889** (28 tasks at 3/3) | 0.889 (28 at 3/3) | E33 v3, 36 tasks x 3 |
| KV pool | 20,992 MiB, 206,863 tokens | - | serverlog |

## Predictions

1. **P1 starts and serves:** yes. **HELD.**
2. **P2 short answers no slower** (D1500 mean >= 70.1): 71.69. **HELD** (one request per round; see E190's correction).
3. **P3 32K no slower** (P32K decode mean >= 51.5): 52.75. **HELD.**
4. **P4 memory accuracy kept** (>= 14/20): 15/20. **HELD.**
5. **P5 tool use kept** (>= 0.856): 0.889. **HELD.**

## Conditions

A CPU render from another job ran 09:38-10:04Z during the memory pass (load average rose to ~100); speed round 1
(09:36-09:38Z) finished before it, round 2 (10:31Z) ran quiet. Memory-job wall times (median 12.4 s vs IF 8.3 s) are
therefore not comparable and are not claimed.
