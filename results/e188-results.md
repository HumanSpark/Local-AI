<!--
# File: results/e188-results.md
# Purpose: Results of E188 - Inkling-2-Mini Unbound v3 (CIRU Halo v1.7.0) on the harder E156 coding bank.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Scores results/e188-prereg.md (frozen 0a975986, before any call) with tools/score_e188.py ->
# results/e188/score.json, against the E156 reference arms (results/e156-results.md, results/e156/raw/<arm>/).
# Runs 2026-11-30 11:56-20:46Z, kernel 7.0.0-44-generic, same runtime/model/flags as E187 UV. Conditions log:
# results/e188/conditions.md (internal; six render pauses, CPU neighbours).
-->

# E188 RESULTS - Unbound v3 on the harder coding bank

## In plain English

On the harder of our coding banks - ten real fixes, up to an hour each - the new Inkling solved 8 of 10. That ties
Claude Sonnet 5.5 and Opus 5.5 (8 each) and our 27B alternative, one behind production (9). What did not carry over
from yesterday's easy bank is the speed. It still writes far less than production, about 29% as many words, but it
took 5.6 hours of task time to production's 3.5, because each step of its work takes about three and a half times as
long. Both tasks it missed ran out of the hour while still working; it did not give up early with a wrong fix, as it
did once on the easy bank. One of its misses is a task production also failed; the other, production solved and both
Claude models missed. It is a capable coder on hard work, and slower than production in practice: not a switch.

## Results

| Arm | Passed | Total task time | Output tokens | Turns | Source |
|---|---|---|---|---|---|
| **UV Unbound v3 (this run)** | **8/10** | **20,001 s (5.56 h)** | 178,763 | 496 | `results/e188/score.json` |
| H production (Flash-Next on Halogen 0.18.23) | 9/10 | 12,601 s (3.50 h) | 613,348 | 1,084 | `results/e156/raw/H` |
| T27 (Qwen3.8-27B on Talus) | 8/10 | 4.52 h | 440,003 | - | `results/e156-results.md` |
| S Claude Sonnet 5.5 | 8/10 | 0.61 h | 107,781 | - | same |
| O Claude Opus 5.5 | 8/10 | 0.94 h | 147,381 | - | same |

Per task (P pass, f fail, seconds):

| Task | H | T27 | S | O | UV |
|---|---|---|---|---|---|
| clearmail-a5fc6d93b | P 1482 | P 2148 | P 192 | P 314 | P 3604 (tests passed at the budget) |
| clearmail-f7d71f21c | P 917 | P 1078 | P 161 | P 185 | P 2702 |
| clearmail-ea3f86782 | P 860 | P 839 | P 135 | P 225 | P 347 |
| sparkforge-baab4031f | P 1383 | P 699 | P 63 | P 57 | P 292 |
| sparkforge-99cb03e95 | P 1943 | P 3630 | f 695 | f 503 | **f 3603 (timeout)** |
| sparkforge-49785eb67 | P 769 | P 755 | P 43 | P 164 | P 892 |
| sparkforge-ccf81588b | P 1214 | f 1559 | f 122 | P 460 | P 3047 |
| workstation-dotfiles-d6d81ce51 | f 1479 | f 2732 | P 406 | f 677 | **f 3605 (timeout)** |
| workstation-dotfiles-ad8324027 | P 1237 | P 1269 | P 311 | P 462 | P 990 |
| workstation-dotfiles-08dad841c | P 1312 | P 1564 | P 68 | P 325 | P 914 |

Per turn: UV 40.3 s and 360 output tokens; H 11.6 s and 566 tokens. Prompt tokens per turn: UV 51,631; H 97,159.

## Predictions

1. **P1 solves at least 6 of 10** (`arms.UV.pass_count`): 8. **HELD.**
2. **P2 below production** (pass_count < 9): 8. **HELD** (by one task; E156's own caveat: a 1-2 task gap on 10 tasks is
   not evidence).
3. **P3 faster than production in total** (sum of `wall_time` < 12,600 s): 20,001 s. **FALSIFIED** - 59% slower.
4. **P4 at least one quick wrong finish** (failed, `model-done`, under 300 s): none; both fails are budget timeouts.
   **FALSIFIED.**

## Why it is slower here (not resolved)

E187's easy bank finished in 31% of stock Inkling's time because it wrote half as much. Here it writes 29% of
production's tokens and still takes 159% of the time, so the cost is per turn, not in the writing: 40 s a turn against
11.6. Leading candidate: the conversation is re-read (prefilled) on each turn. **Config fact, found at scoring:** the server ran with `enable_prefix_caching: False` (`raw/UV.serverlog` startup args) because our runner starts CIRU with `--mode single`, whose prefix-cache default is off (`scripts/serve.sh`: on only in vision mode; `--prefix-cache` turns it on). The same holds for every CIRU coding arm so far (E172, E186, E187, E188). The author's published figures use prefix caching. Its effect on these times is NOT measured: queued as E189 (same bank, `--prefix-cache`). At its measured ~2,000
tok/s prefill, 51,600 prompt tokens alone is ~26 s, close to the gap, whereas Halogen reuses the cached prefix. A check:
log prefix-cache hits per request in the vLLM serverlog, or one task with prefix caching confirmed on. Decode is also
slower than production (55.9 vs ~80 tok/s, E187), which accounts for a few seconds a turn, not thirty.

## Deviations and conditions

- **Six pauses for 3D renders on the same GPU** (owner: renders before tests), by `tools/bench_pause.sh`, each resumed by rerunning
  `results/e188/run.sh`. Task 5 was cut three times (14:16, 14:35, 15:15Z) and counted only on its completed fourth
  attempt; tasks 7 and 9 were each cut once and rerun. Only completed attempts are scored; cut attempts are kept as
  `*.interrupted-*.json` or excluded by the scorer.
- **A pause bug found and fixed in the run:** a mid-task pause stopped the engine mid-answer and the harness recorded
  it as `model-done` (a false result). The resume rule now reruns any record carrying a vLLM `abort` or no terminal
  record (7526312e), and `tools/score_e188.py` applies the same test.
- **CPU neighbours** (no GPU sharing): voice-model renders on the CPU (~15:50-16:45Z, nice 10, 12 threads) and CPU
  3D-render tests (from 18:14Z, nice 19, 12 threads). They may have slowed the in-container test runs
  slightly; P3 is missed by 7,400 s, far more than they could explain.
- Speed run at start (`raw/UV/speed.json`): D1500 decode 55.85 tok/s, matching E187 (55.89).
