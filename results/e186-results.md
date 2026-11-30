<!--
# File: results/e186-results.md
# Purpose: Results of E186 - Tess-4.5 vs Inkling-2-Mini on CIRU v1.6.0 with fitted weights: memory jobs, tool use, E154 coding, speed.
# Project: sparkbench | Date: 2026-11-29
#
# Overview: Scores the frozen predictions in results/e186-prereg.md (no amendments) from results/e186/raw/{TF,IF}/
# (speed.json, tooluse.json, 15 E154 task files each) and results/e186/memory/score.json (run_e170.py grade). One run per
# arm. Kernel 7.0.0-44. Runtime ciru-e186 (CIRU vLLM fork b1dcc9e6 + Tess pack v1.6.0 overlay, JIT-built hip .so, stock
# ROCm 10 ROCr). Paused more than once for sparkscene renders; no DeviceLost in either server log.
-->

# E186 RESULTS - Tess-4.5 vs Inkling-2-Mini, CIRU v1.6.0, fitted weights

## In plain English

We ran both models as their packages ship, on the engine they were built for, across four tests: memory jobs, our
tool-use suite, our first coding bank and speed.

**Tess was better at tool use and memory updates. Inkling was faster and passed one more coding task.** Neither beats
what production already does.

- **Tool use:** Tess got 96% of attempts right; Inkling got 89%. Tess's only misses were three "do this only if"
  tasks. Inkling missed on eight different tasks, including one date task it never got right.
- **Memory:** Tess applied 17 of 20 updates exactly, Inkling 15, the same split as the quick test (E185). Both gave no
  answer on one extraction job (X12): each spent its full 16,384-token allowance thinking.
- **Coding:** Inkling passed 15 of 15, Tess 14 of 15. Tess's miss was a timeout on the one task Inkling only just
  finished (1,201 s against a 1,200 s limit), so that gap is a coin flip, not a skill difference. Tess finished its
  tasks in less than half Inkling's median time (265 s vs 601 s).
- **Speed:** Inkling decoded faster on short and long prompts (72 vs 59 tok/s on the short one, 53 vs 42 at 32K).
  Tess reuses Inkling's draft model, and Inkling's package now carries a newer refit; either may explain it.

**Against production** (Qwen3.8 Flash-Next on Halogen): production scored 100% on this tool-use suite (E165) and 15/15
on this coding bank. Tess and Inkling both fall short on tool use, so this result does not support a production
switch.

## Results

| Field | Tess (TF) | Inkling (IF) |
|---|---|---|
| E170b update exact | **17/20** | 15/20 |
| E170b extract F1 | 0.983 | 0.983 |
| E170b extract valid | 29/30 (X12 `length`, empty) | 29/30 (X12 `length`, empty) |
| E170b median s/task | 7.03 | 8.32 |
| E170b total s | 684.8 | 882.9 |
| Tool use (E33 v3, 36 tasks x 3) mean success | **0.963** (33 tasks at 3/3) | 0.889 (28 tasks at 3/3) |
| E154 coding pass | 14/15 | **15/15** |
| E154 median wall s | 265 | 601 |
| E154 total wall s | 7,699 | 9,653 |
| speed D1500 decode tok/s (thinking on) | 59.27 | **72.29** |
| speed P8K decode / prefill tok/s | 55.21 / 2,196.7 | 55.83 / 2,155.3 |
| speed P32K decode / prefill tok/s | 42.04 / 2,005.3 | 53.06 / 1,996.2 |

- Tool-use misses. TF: `c1b-urgent-onlyif` 2/3, `c4b-date-before-onlyif` 2/3, `c5b-date-after-onlyif` 1/3. IF:
  `d1-delay-letter`, `m2-letter-remind`, `m3-lookup-email-meet`, `m5-letter-sheet`, `c4-date-before` 2/3 each;
  `n3-meeting` 1/3, `c5b-date-after-onlyif` 1/3, `c5-date-after` 0/3. No leaks in either arm.
- Memory inexact updates. TF: U04, U10, U14. IF: U03, U04, U10, U11, U14.
- Coding: TF failed `sparkforge-121daf792` on timeout (1,202 s, 10 turns, tests still failing); IF passed it in 1,201 s.
  No length stops or malformed tool calls in either arm.

## Predictions

1. **P1 Tess is not better at coding** (`TF.e154.pass_count` <= `IF.e154.pass_count`): 14 vs 15. **HELD.** A one-task
   gap on a timeout edge; the prereg already says 1-2 tasks is not evidence.
2. **P2 Tess is not better at tool use** (`TF.tooluse.mean_success` <= IF + 0.05 = 0.939): 0.963. **FALSIFIED.**
3. **P3 Tess holds its memory-job edge** (`TF.e170b.update_exact` >= IF): 17 vs 15. **HELD.**
4. **P4 Tess answers every extraction job** (`TF.e170b.extract_valid` = 30/30): 29/30. **FALSIFIED** (X12 runaway).
5. **P5 fitted weights restore speed** (`IF.speed.D1500.decode_tps` >= 61.9): 72.29. **HELD.**
6. **P6 no speed difference** (TF within 15% of IF on D1500): 59.27 is 18.0% below 72.29. **FALSIFIED.**

## Deviations and notes

- **Pass-2 rerun.** The first tool-use pass failed rc=2 for both arms with no model calls (`--thinking ''`); fixed in
  `393a4877` (`kw_effort` returns `default` for TF/IF) and rerun. Nothing scored came from the failed attempt.
- **Pauses.** Sparkscene renders took the GPU more than once. Earlier pauses stopped the runner and resumed it
  (`run-resumed.out`); the last waited for the IF coding arm to finish (22:20Z), then pass 2 resumed at 22:28Z via
  `results/e186/resume_pass2.sh`. Completed task files were kept; no task was scored from a run that was cut off.
  Each arm's server was started fresh after a GPU-settle check (GTT back to baseline).
- **Speed is n=1.** P6's 18% gap is just past the 15% speculative-decode spread rule; P32K's 26% gap is clearer. The
  drafter-mismatch explanation is untested: CIRU logs acceptance, and a repeat with acceptance read out would settle it.

## Limits

n=1 per arm per bank. E154 is the easiest coding rung (production passes 15/15), so it cannot separate two strong
models; Tess's faster task times are the more informative coding signal. The tool-use gap (0.074) is three runs per
task over 36 tasks.

## What would change the next step

- No production switch on this evidence: production leads both on tool use (1.0) and ties on E154.
- If the owner wants Tess pursued as a local agent model: the coding ladder's next rungs (E156, then E167) on Tess
  alone, and a speed repeat with draft acceptance logged.
