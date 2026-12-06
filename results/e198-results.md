<!--
# File: results/e198-results.md
# Purpose: Results of E198, the Qwen4-35B-A3B local trial, scored against results/e198-prereg.md.
# Project: sparkbench | Date: 2026-12-04
#
# Overview: Plain English first, then the per-arm tables. All arms scored by 2026-12-05 11:55Z: Q48 (Q8_0, default
# high thinking), Q48L (Q8_0, low), Q44 (Q4_K_M), the E156 large changes for all three, and the KFL rerun. Raw files:
# results/e198/raw/<arm>/, tool use in results/tool-use/E33-results-e198-<arm>.json.
-->

## In plain English

**Final, 2026-12-05.** Qwen4 35B, released 3 Dec, does everyday work on our box perfectly: every one of the 15 everyday
coding fixes at both file sizes (8-bit and 4-bit) and both thinking levels, 23 or 24 of 24 hard document questions,
and perfect tool use. Thinking lightly makes it about a quarter faster per fix at no cost on these tests.

On the ten larger code changes it solved 8 (8-bit file, either thinking level) or 7 (4-bit file), against 9 for
production (Flash-Next on Halogen). It writes about 48 tokens a second on llama.cpp against production's ~80. So on
llama.cpp it is a strong model but not a production switch (F212). The same model on Halogen is tested in E203.

## High v low thinking (scored 2026-12-04 ~11:00Z)

| Test | High (Q48, default) | Low (Q48L) |
|---|---|---|
| Everyday coding fixes (E154) | 15/15 | 15/15 |
| Mean time per fix | 208 s (max 418) | 155 s (max 354) |
| Output tokens, all 15 fixes | 97,406 | 62,034 |
| Model turns, all 15 fixes | 307 | 229 |
| Document questions (l5) | 24/24, median 5.7 s | 23/24, median 3.7 s |
| Document questions (pr1) | 12/12, median 5.9 s | 12/12, median 4.1 s |
| Tool use, 36 tasks | 100% | 100% |

Predictions (amendment 2):

- **Q7** (Q48L E154 passed >= 13): 15. HELD.
- **Q8** (Q48L mean wall_time at least 25% below 208 s): 155 s, 25.5% below. HELD, narrowly.
- **Q9** (Q48L l5 correct >= 22): 23. HELD.
- **Effect check:** the server does not report reasoning tokens separately (reasoning_tokens is 0 in
  both arms), so the check uses total output tokens: 36% fewer at low, with 25% fewer turns and
  lower answer latency. The setting reached the model.

## Harness notes

- The l5 and pr1 JSON headers carry stale `model` and `server_bin` labels (the old production model
  and engine) in both arms. They are labels only: the server logs show the Qwen4 Q8_0 file loaded on
  llama.cpp 59b716523. FIXED 2026-12-04 ~18:05Z in tools/run_ps_eval.py: with --external the summary now
  records `served_model` from the engine's /v1/models and `server_bin` null. Runs from E199 QAB's l5/pr1 onward may
  still carry the old label if they started before the fix.

## Smaller file, Q4_K_M (Q44, default thinking; scored 2026-12-04 11:45Z; tool use scored 13:22Z)

| Test | Q8_0 (Q48) | Q4_K_M (Q44) |
|---|---|---|
| Everyday coding fixes (E154) | 15/15 | 15/15 |
| Mean time per fix | 208 s (max 418) | 159 s (max 370) |
| Document questions (l5) | 24/24, median 5.7 s | 23/24, median 5.4 s |
| Document questions (pr1) | 12/12, median 5.9 s | 12/12, median 4.1 s |
| Short answer / 8K / 32K document (median) | 22.4 / 35.0 / 72.6 s | 14.6 / 30.3 / 61.8 s |
| Tool use, 36 tasks | 100% | 100% (0 leaked-format runs) |
| Load time | 28 s | 20 s |

## Large changes, E156 (Q48, Q8_0, default thinking; window 3, 4 Dec 14:00-16:07Z)

| Model | Passed | Total time | Mean per task |
|---|---|---|---|
| Qwen4 Q8_0 (Q48) | **8/10** | 7,010 s | 701 s |
| Qwen4 Q8_0, low thinking (Q48L, window D, 4-5 Dec 23:00-00:39Z) | **8/10** | 5,719 s | 572 s |
| Production Flash-Next (E188 reference) | 9/10 | 12,601 s | 1,260 s |
| Unbound v3 (E188) | 8/10 | 20,001 s | 2,000 s |

Q6 (>= 5/10) HELD. Failures: sparkforge-99cb03e95 (799 s), workstation-dotfiles-d6d81ce51 (1,345 s). One run each, so
one task is noise. Restore VERIFIED 16:06:50Z. Thermal: max Tctl 98.4 C at 14:47:30Z, 10 of 762 samples >= 95 C, no trip.
Per amendment 2, E156 at low thinking (Q48L) is next (window D, 23:00-01:10Z).

**Q48L (scored 2026-12-05 01:40Z):** 8/10, the same as default thinking, in 18% less total time (5,719 s against
7,010 s). Failures: sparkforge-ccf81588b (670 s) and workstation-dotfiles-d6d81ce51 (1,572 s). d6d81ce51 failed at
both thinking levels; the other failure differs, so one task either way is noise. Relay restored VERIFIED 00:39:25Z. Thermal (router's log, relayed 5 Dec ~02:2xZ, not read directly): no trip, max
97.2 C at 23:58:10Z, 10 of 792 samples >= 95 C.
**Production decision (owner 5 Dec ~01:35Z: switch only when safe and materially better):** not materially better
yet. Qwen4 matches production on everyday fixes (15/15) and is one task behind on large changes (8 against 9), with
faster large-change totals but slower decode (~48 against ~80 tok/s). Production stays on Flash-Next; the switch is
held until a Qwen4 build or setting beats it.

## KFL rerun: production Flash-Next on Halogen, everyday fixes (E154), window Sat 5 Dec 07:55-08:35Z

Coding only, after the 4 Dec run sent KFL down the suites-only branch (fix eadfc9cb, amendment 4). Halogen 0.18.23,
community template, effort low (the production setting).

| Model on engine | Passed | Mean time per fix | Max |
|---|---|---|---|
| Flash-Next on Halogen, effort low (KFL) | **15/15** | 151 s | 327 s |
| Qwen4 Q4_K_M on llama.cpp, default thinking (Q44) | 15/15 | 159 s | 370 s |
| Qwen4 Q8_0 on llama.cpp, low thinking (Q48L) | see above | 155 s | - |

- **Q10** (KFL `passed` >= 14) - HELD: 15.
- **Q11** (KFL mean `wall_time` < 300 s) - HELD: 151 s.
- Comparison: 151 s against 159 s and 155 s is a gap under 15%, so not called. Flash-Next on Halogen decodes ~80 tok/s
  against Qwen4 on llama.cpp's ~48, yet finishes these fixes in about the same time: on this bank the time goes to
  agent turns and tests, not raw decode. Relay restored VERIFIED 08:35:02Z.

## Q44 on E156: Qwen4 Q4_K_M on llama.cpp, default thinking, 10 larger changes (window Sat 5 Dec 09:35-11:17Z; scored 11:55Z)

| Model on engine | Passed | Total time | Mean per task |
|---|---|---|---|
| Qwen4 Q4_K_M on llama.cpp, default thinking (Q44) | **7/10** | 5,683 s | 568 s |
| Qwen4 Q8_0 on llama.cpp, default thinking (Q48) | 8/10 | 7,010 s | 701 s |
| Qwen4 Q8_0 on llama.cpp, low thinking (Q48L) | 8/10 | 5,719 s | 572 s |
| Flash-Next on Halogen, production (E188 reference) | 9/10 | 12,601 s | 1,260 s |

- **Q12** (Q44 `passed` >= 7/10) - HELD, at the floor: 7.
- **Q13** (Q44 total `wall_time` < 7,010 s; gap under 15% not called) - HELD: 5,683 s, 18.9% below Q48.
- Failures: sparkforge-99cb03e95 (1,001 s), sparkforge-ccf81588b (812 s), workstation-dotfiles-d6d81ce51 (1,174 s).
  d6d81ce51 has now failed in all three Qwen4 runs; each of the other two failed in one earlier Qwen4 run. One run each.
- Relay restored VERIFIED 11:17:19Z (production probe passed, decode 79.7 tok/s).
- **Production decision:** held. The 4-bit file is the fastest Qwen4 setup on large changes but two tasks behind
  Flash-Next on Halogen (7 against 9). Not materially better. Next Qwen4 candidate: our own calibrated build
  (docs/qwen4-own-build.md, queue row M), since this 4-bit file is ggml-org's uncalibrated one.
