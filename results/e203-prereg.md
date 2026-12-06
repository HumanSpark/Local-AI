<!--
# File: results/e203-prereg.md
# Purpose: Pre-registration for E203 - Qwen4-35B-A3B on Halogen 0.22.0 through the same battery stock Qwen4 ran in E198.
# Project: sparkbench | Date: 2026-12-06
#
# Overview: Owner 6 Dec ~14:15Z: after the Halogen Qwen4 red-team, "full benchmark" on this model; chose "same battery as
# stock Qwen4". Runner tools/run_e154_arms.sh arm HQ4 via results/e203/window.sh (bench window: chat down). Reference
# arm Q44 (Qwen4 Q4_K_M on llama.cpp 59b716523, E198). Raw: results/e203/raw/HQ4/. Written before any E203 run; the
# speed probe from the red-team window (results/redteam/HQ4-speed.json, 14:00Z) is context, not an E203 result.
-->

# E203 PRE-REGISTRATION - Qwen4 on Halogen against stock Qwen4

## In plain English

Halogen, the engine production already runs, released a build today (0.22.0) that serves Qwen4-35B-A3B in its own
4-bit format with a lookup table and a draft head. In a first speed check it wrote about 2.2 times as fast as stock
Qwen4 on llama.cpp. Speed is not the question here: we test whether Halogen's own 4-bit copy is as GOOD as stock Qwen4
on our everyday coding fixes, larger code changes, document questions and tool use, by running exactly the tests stock
Qwen4 ran on 4-5 December. Nothing here has been run yet.

## Arm

| Arm | What | Source, pinned |
|---|---|---|
| HQ4 | Qwen4-35B-A3B ht4 (4-bit, 18.4 GB) + n-gram table (20.5 GB, file cache) + draft head, on Halogen 0.22.0 | peonist-ai/halogen-qwen4-35b-a3b-ht4 @ 8f0cd129; image sha256:6755f53f...2f2e (MANIFEST) |

Engine: the image's defaults (262,144 context, 4 slots, draft head on) plus HALOGEN_MAX_TOKENS_CAP=150000; the model's
own tokenizer and chat template. Sampling as Q44: temperature 1.0, top_p 0.95, top_k 20; reasoning effort the template
default (high; the server logs "efforts low|high|xhigh|off (default high)"). Same runners, banks and timeouts as E198:
speed (tools/e195_speed.py), E154 coding (15 fixes, `--isolate podman`, 1200 s per task), suites l5, pr1 and tool use,
then E156 (10 larger changes) in a second window only if E154 passes >= 14. One run each.

## Predictions (field named for each)

1. **H1:** HQ4 E154 `passed` >= 14 of 15. (Q44: 15.)
2. **H2:** HQ4 E154 mean `wall_time` per task is at least 30% below Q44's 159 s, i.e. <= 111 s. (Decode measured 2.2x;
   tool turns and test runs do not speed up, so well under 2.2x.)
3. **H3:** HQ4 l5 correct >= 22 of 24. (Q44: 23.)
4. **H4:** HQ4 tool use, 36 tasks: score >= 0.94. (Q44: 1.00.)
5. **H5 (if E156 runs):** HQ4 E156 `passed` within 1 of Q44's 7 of 10, i.e. 6 to 8.

## Decision rule

If HQ4 holds H1, H3, H4 and H5, Halogen Qwen4 is a candidate against production (Flash-Next on Halogen) on the harder
banks; a production change is the owner's decision. If HQ4 falls 2 or more below Q44 on E154 or E156, the 4-bit
format or the lookup table is the suspect and the result is recorded as a quality cost of the speed. One run each:
a 1-task gap is noise.

## Declared risks

- The engine is closed source and one day old for this model; a load failure or template fault is a finding.
- Q44's figures come from llama.cpp 59b716523 on 4-5 Dec (kernel and build drift since, see F57); the comparison is
  between setups as they were run, not a same-day pair.
- The lookup table is read from disk through the page cache; a cold cache can slow the first tasks.
