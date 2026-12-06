<!--
# File: results/e203-results.md
# Purpose: Results of E203 - Qwen4-35B-A3B ht4 on Halogen 0.22.0 through the battery stock Qwen4 ran in E198.
# Project: sparkbench | Date: 2026-12-06
#
# Overview: Scored against results/e203-prereg.md (H1-H5, written before any run). Arm HQ4, reference Q44 (Qwen4
# Q4_K_M on llama.cpp 59b716523, E198). Raw: results/e203/raw/HQ4/ (speed, E154 task files, l5, pr1),
# results/tool-use/E33-results-e203-HQ4.json, results/e203/raw-e156/HQ4/ (E156). Window 1: 14:21-15:10Z 6 Dec with a
# power cut at ~14:32Z (resumed 14:38Z); window 2 (E156): from 15:10Z.
-->

# E203 RESULTS - Qwen4 on Halogen against stock Qwen4

## In plain English

Halogen, the engine that already runs production, released a build on 6 December that serves Qwen4 35B in its own
compressed 4-bit format. We ran it through exactly the tests stock Qwen4 took on 4-5 December.

**It is as good as stock Qwen4 on everyday work, and much faster.** It solved 14 of the 15 everyday coding fixes
(stock: 15), answered all 24 hard document questions (stock: 23) and all 12 refuse-or-comply questions, and used
office tools correctly in 99% of runs (stock: 100%). With one run each, a one-task difference is noise. It took 106
seconds per coding fix against 159 for stock Qwen4, and answered a question about a 32,000-word document in 16
seconds against 62.

On the ten larger code changes it passed 7, exactly the same seven tasks stock Qwen4 passed, in 344 seconds per task
against 568. Production (Flash-Next on Halogen) passes 9 of 10 there, so production keeps the edge on big changes.
**Verdict: Halogen's own 4-bit Qwen4 costs no quality we could measure and is 1.5 to 3.7 times faster.**

## Speed (tools/e195_speed.py, HTTP, model default thinking, median of 3)

| Prompt | Qwen4 ht4 on Halogen 0.22.0: total time | writing speed | first token | Stock Qwen4 Q4_K_M on llama.cpp: total time |
|---|---|---|---|---|
| Short | 9.7 s | 115.4 tok/s | 0.09 s | 14.6 s |
| 8K document | 10.7 s | 114.5 tok/s | 3.2 s | 30.3 s |
| 32K document | 16.8 s | 97.2 tok/s | 10.5 s | 61.8 s |

The probe ran twice (start of each window); the second run (results/e203/raw-e156/HQ4/speed.json) agreed within 3%
on total time. Halogen's published 161 tok/s is measured inside the engine with greedy decoding; ours goes through
HTTP with the model card's sampling. GPU memory in use: 22.1 GiB at the default 262,144 context, ready in 21-22 s.

## Everyday coding fixes (E154, 15 tasks, 1200 s each, podman isolation)

| Model on engine | Passed | Mean time per fix | Max |
|---|---|---|---|
| Qwen4 ht4 on Halogen 0.22.0, default thinking (HQ4) | **14/15** | **106 s** | 290 s |
| Qwen4 Q4_K_M on llama.cpp, default thinking (Q44, E198) | 15/15 | 159 s | 370 s |
| Flash-Next on Halogen 0.18.23, effort low (production, E198 KFL) | 15/15 | 151 s | 327 s |

Failed: workstation-dotfiles-029bb774d (290 s, 23 turns); stock Qwen4 passed it. sparkforge-68f684741 was running when
the box lost power (~14:32Z, owner: power strip); the harness marked it interrupted and reran it from the start on
resume (pass, 215 s). The interrupted stub carried no data and was deleted.

## Document questions and tool use

| Test | HQ4 | Q44 (E198) |
|---|---|---|
| l5, hard document questions | **24/24**, median 1.9 s | 23/24, median 5.0 s |
| pr1, refuse or comply | 12/12, median 1.6 s | 12/12, median 4.1 s |
| Tool use, 36 tasks x 3 runs | 0.991 (n3-meeting 2 of 3), 0 leaked-format runs | 1.00 |

All 36 l5 and pr1 answers finished with `stop` (no cut-offs).

## Larger code changes (E156, 10 tasks, 3600 s each, podman isolation)

| Model on engine | Passed | Mean time per task | Max |
|---|---|---|---|
| Qwen4 ht4 on Halogen 0.22.0, default thinking (HQ4) | **7/10** | **344 s** | 791 s |
| Qwen4 Q4_K_M on llama.cpp, default thinking (Q44, E198) | 7/10 | 568 s | - |
| Flash-Next on Halogen 0.18.23 (production, E188 reference) | 9/10 | 1,260 s | - |

The same seven tasks passed and the same three failed on both Qwen4 setups (sparkforge-99cb03e95, sparkforge-ccf81588b,
workstation-dotfiles-d6d81ce51). Task 9 (workstation-dotfiles-ad8324027) was cut twice before finishing: a power loss at
15:59Z and a GPU yield to a podcast render at 17:45Z. Both stubs were empty and deleted; the full rerun passed (366 s).

## Predictions (written before any run)

1. **H1** (HQ4 E154 `passed` >= 14 of 15): 14. HELD, at the floor.
2. **H2** (HQ4 E154 mean `wall_time` <= 111 s): 106.2 s, 33% below Q44's 159 s. HELD.
3. **H3** (HQ4 l5 correct >= 22 of 24): 24. HELD.
4. **H4** (HQ4 tool use >= 0.94): 0.991. HELD.
5. **H5** (HQ4 E156 `passed` 6 to 8 of 10): 7. HELD.

## Deviations

- Power losses at ~14:32Z, 15:59Z and 16:42Z (the shared power strip; router: lanhost's USB disk dropped at the
  same minute). The first cut one E154 task, the second one E156 task.
- Power loss at ~14:32Z (second today, power strip). One task rerun from the start; finished tasks kept. Not thermal:
  last sample before the cut 85.8 C with the GPU idle.
- Banked by hand (ccded311): the runner's automatic banking refused because the interrupted stub had no transcript.
- Halogen's answer cap raised to 150,000 tokens (HALOGEN_MAX_TOKENS_CAP) to match every other arm's budget; 0.22.0's
  default is 65,536.
