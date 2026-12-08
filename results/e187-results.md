<!--
# File: results/e187-results.md
# Purpose: Results of E187 - Inkling-2-Mini Unbound v3 (CIRU Halo v1.7.0 bundle) against E186's stock Inkling arm.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Scores results/e187-prereg.md (frozen f757f653, P4 wording fixed before any UV call) against
# results/e187/raw/UV/speed{,_r1}.json, results/e187/memory/{out-UV,score}.json, results/tool-use/E33-results-e187-UV.json
# and results/e187/score.json. Runs 2026-11-30 09:31-11:44Z, kernel 7.0.0-44-generic, livepatch checkState checked /
# patchState nothing-to-apply. Comparison arm: E186 IF (2026-11-29, same box, kernel, venv, vLLM fork commit, flags).
-->

# E187 RESULTS - Inkling-2-Mini Unbound v3 vs stock Inkling (E186)

## In plain English

The CIRU author's new "Unbound v3" Inkling does what he said about thinking, and not what he said about speed. On our
identical tests it wrote about a third as many words to do the memory jobs and half as many on the coding bank, and it
got as much or more right: memory updates 18 of 20 (stock 15), tool use 0.935 (stock 0.889), coding 14 of 15 (stock
15). Because it thinks less, whole jobs finish far sooner - the coding bank took 51 minutes of task time instead of 2.7 hours - even
though each token comes out more slowly: 55.7 tokens per second against stock's 72.3, not the 85 his page claims. The one coding task it lost, it gave up on after 91 seconds with a wrong fix, where stock Inkling worked for 20
minutes and got it right: the price of shorter thinking, seen once. It still does not replace production, which scores
1.0 on tool use.

## Results

| Measure | UV (Unbound v3) | IF (stock, E186) | Source |
|---|---|---|---|
| Short-answer decode tok/s (D1500), r1 / r2 | 55.56 / 55.89 | 72.29 | `raw/UV/speed_r1.json`, `raw/UV/speed.json` |
| Decode after 8K / 32K (r2) | 54.24 / 48.40 | 55.83 / 53.06 | same |
| Prefill tok/s at 8K / 32K (r2) | 2,206.5 / 1,994.9 | 2,155.3 / 1,996.2 | same |
| Memory bank output tokens (50 identical prompts) | **25,746** (median 448) | 77,579 (median 687.5) | `memory/out-UV.json` |
| Memory bank wall time | 5.4 min | 14.7 min | window.log |
| Memory updates exact | **18/20** | 15/20 | `memory/score.json` |
| Memory extract F1 / valid | 0.987 / 30/30 | 0.983 / 29/30 | same |
| Tool use mean success (36 x 3) | **0.935** (31 tasks at 3/3) | 0.889 (28 at 3/3) | `tool-use/E33-results-e187-UV.json` |
| Coding passed (E154, 15 tasks) | 14/15 | 15/15 | `e187/score.json` |
| Coding output tokens | 74,481 | 152,276 | per-task `usage.completion_tokens` |
| Coding wall time | **3,036 s** (median 177) | 9,653 s (median 601) | per-task `wall_time` |

Tool use moved on five tasks: better on m2 and m5 (multi-step letters) and c5 / c5b (date conditions), worse on
d1-delay-letter (asked for details instead of drafting, 1/3 vs 2/3). The coding miss is `sparkforge-121daf792`:
`model-done` after 9 turns and 91 s with 2 of 35 tests failing; IF passed it at 1,201 s and Tess (E186 TF) timed out.

## Predictions

1. **P1 decode at least 80 tok/s** (`speed.json summary.D1500.decode_tps`): 55.89 (r1 55.56). **FALSIFIED.** Slower
   than stock by 23%, and the two runs differ by 0.6%, so the gap is real.
2. **P2 memory output tokens at most 54,305**: 25,746 (33% of stock). **HELD.**
3. **P3 memory updates at least 14/20**: 18/20. **HELD.**
4. **P4 tool use at least 0.856**: 0.935. **HELD.**
5. **P5 coding at least 14/15**: 14/15. **HELD** (at the line).
6. **P6 coding wall time at most 7,240 s**: 3,036 s (31% of stock). **HELD.**
7. **P7 no production switch**: production scores 1.0 on tool use (E165); UV 0.935. **HELD.**

## Why it is slower per token (not resolved)

Not measured here. Two candidates, both named in the prereg: (1) we exclude the bundle's prebuilt HIP library and
patched ROCr (E172/E186 practice) and JIT-build from the shipped `.hip`; the author's 85 tok/s figure uses the prebuilt
path; (2) the Unbound weights differ from what the DSpark drafter was trained on, which would change draft acceptance.
Splitting them needs an arm with the prebuilt binaries (a safety decision: they replace a core GPU library) or
acceptance logged per request. Not run.

## Deviations and conditions

- **Interrupted three times for scene renders** (owner: renders before tests), each by `tools/bench_pause.sh` or an
  equivalent TERM, resumed by rerunning `results/e187/run_passes.sh`. Coding tasks finished before a pause were kept;
  no task was cut off (the 10:30 pause landed after task 8 completed, the 11:33 pause after task 14). Speed and memory
  had no GPU neighbour: scene's own file times put its renders at 09:24-09:30Z and 09:47-09:49Z, before and between
  them; only four stills overlapped the tool-use pass, which is scored on correctness.
- The speed repeat (r2) was added on the day (the n=1 rule for speed claims), before pass 3; r1 kept as `speed_r1.json`.
- Owner present all day; no DeviceLost.

## Correction (2026-12-08, found while documenting CIRU run settings for docs/ciru-run-settings.md)

The one coding failure, `sparkforge-121daf792`, was not the model giving up. Task 8 started after task 7 finished at
10:29:29Z and ended 91 s later (`wall_time` 91.1), the same moment the bench window closed and production restarted
(`results/e187/raw/window.log`, "window CLOSED" 10:30:59Z). The harness recorded it as `model-done` and the resumed run
skipped it. It is a harness-cut task, not a finding: Unbound v3 scored 14 of 14 valid tasks, with one task not
measured. "No task was cut off" above is wrong for this task. All coding requests ran greedy (temperature 0, top_p 1,
the harness default at b6df760c), not the model card's sampling.
