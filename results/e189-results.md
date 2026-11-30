<!--
# File: results/e189-results.md
# Purpose: Results of E189 - E188 (Unbound v3, E156 bank) rerun with vLLM prefix caching on, one flag changed.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Scores results/e189-prereg.md (frozen ebc65273, before any call) from results/e189/score.json
# (tools/score_e188.py --raw results/e189/raw/UP) and raw/UP/speed.json, against E188 UV and E156 H. Runs 2026-11-30
# 20:50-22:35Z, kernel 7.0.0-44-generic. Conditions: results/e189/conditions.md.
-->

# E189 RESULTS - prefix caching on: the slow turns were the cache, not the model

## In plain English

Yesterday's hard-bank run had the new Inkling taking 40 seconds per step of work, against production's 12. We found a
caching option switched off in the way we start it, so it re-read the whole conversation at every step. With that one
option on, the same ten tasks took 1.4 hours instead of 5.6, at 9 seconds a step - faster per step than production,
and the whole bank in 39% of production's time. It solved 7 of 10 (8 last time; on ten tasks one task either way is
noise). So the new Inkling is not slow on hard work; our setting was. This also means every earlier CIRU coding time
in this lab was measured with the same handicap.

## Results

| Measure | UP (cache on) | UV (cache off, E188) | H production (E156) | Source |
|---|---|---|---|---|
| Passed | 7/10 | 8/10 | 9/10 | `e189/score.json`, `e188/score.json` |
| Total task time | **4,964 s (1.38 h)** | 20,001 s (5.56 h) | 12,601 s (3.50 h) | per-task `wall_time` |
| Turns | 544 | 496 | 1,084 | per-task `turns` |
| Seconds per turn | **9.12** | 40.32 | 11.62 | wall / turns |
| Output tokens | 215,167 | 178,763 | 613,348 | `usage.completion_tokens` |
| Prompt tokens per turn | 55,640 | 51,631 | 97,159 | `usage.prompt_tokens` / turns |
| Prefix cache hit rate (serverlog) | median 96.6% (163 readings) | caching off | - | `raw/UP.serverlog` |
| D1500 decode tok/s | 55.35 | 55.85 | - | `raw/UP/speed.json` |
| Prefill tok/s 8K / 32K | 2,214 / 1,998 | 2,154 / 2,005 | - | same |

Per task (P pass, f fail, seconds), UP vs UV: a5fc6d93b P 649 / P 3604; f7d71f21c P 389 / P 2702; ea3f86782 P 176 /
P 347; baab4031f P 86 / P 292; 99cb03e95 f 607 / f 3603; 49785eb67 P 203 / P 892; ccf81588b **f 615 (context overflow)**
/ P 3047; d6d81ce51 f 1107 / f 3605; ad8324027 P 667 / P 990; 08dad841c P 466 / P 914.

## Predictions

1. **P1 faster than production in total** (sum `wall_time` < 12,600 s): 4,964 s. **HELD** (39% of production).
2. **P2 turns at least twice as fast** (wall / turns <= 20.0 s): 9.12 s. **HELD** (4.4x faster than E188).
3. **P3 same capability** (`pass_count` >= 7): 7. **HELD**, at the line.
4. **P4 decode unchanged** (D1500 within 3% of 55.85, i.e. 54.2-57.5): 55.35 (-0.9%). **HELD.**

## The one changed outcome

`sparkforge-ccf81588b` passed in E188 (72 turns, 3,047 s) and failed here: at turn 73 the conversation reached 131,798
tokens and the server refused it (context limit 131,072), `stop_reason` model-error. A real failure of this setup (the
harness does not trim history), not an infrastructure fault; sampling differs run to run, so the same task can take a
longer path. The other nine outcomes are identical to E188.

## What it changes

- F208's time comparison was a configuration result. With caching on, Unbound v3 finishes the hard bank in 39% of
  production's time with one task fewer solved (7 vs 9; 2 tasks on 10 is at the edge of the noise E156 warns about).
- Every CIRU coding arm so far (E172, E186, E187, E188) ran with caching off, so their coding times are pessimistic.
  Speed (decode/prefill) figures are unaffected (P4). The fix for future arms: pass `--prefix-cache` in single mode.

## Deviations and conditions

- One pause for another GPU job (a 3D render, 21:47Z, ~1 min); task 8 cut ~6 min in and rerun.
- CPU neighbours during tasks 8-10: a voice-model job on the CPU (~13 cores) and software-rendered browser checks (~16
  cores), load average ~42. These can only have slowed UP; they also slowed production's decode to ~61 tok/s during
  the relay probe after the run (probe FLAGGED on speed, check passed; both jobs were then capped).
- The scorer prints E188's prediction labels; E189's predictions are scored by hand above from its JSON fields.
