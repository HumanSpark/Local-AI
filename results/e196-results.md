<!--
# File: results/e196-results.md
# Purpose: E196 results - the local halves of E195's cloud-vs-local pairs (Gemma 4 26B, Nemotron 3 Nano 30B, Inkling-2-Mini).
# Project: sparkbench | Date: 2026-12-04
#
# Overview: Scored against results/e196-prereg.md (L1-L3; L4 withdrawn in amendment 1). Local raw:
# results/e196/raw/<arm>/ (speed.json, l5.json, pr1.json, per-task coding JSON), tool use
# results/tool-use/E33-results-e196-<arm>.json. Cloud partners from E195: results/e195/r3/<arm>/,
# results/e195/raw/G4/, results/e195/coding/e154/<arm>/, E195 results table. Local: llama.cpp 616c931e4, Vulkan, Q8_0.
-->

# E196 RESULTS - the same models on our box and in the cloud

## In plain English

We ran three models on our own machine with the same tests they had already taken on rented cloud hardware.

- **Gemma 4 26B did much better on our box than in the cloud:**
  - documents: 23 of 24 here, against 17 in the cloud;
  - coding fixes: 11 of 15 here, against 6 in the cloud.

  The cloud result had led us to write Gemma off. The likely reason: **the cloud host appears to have run Gemma
  without its thinking step.** Its first output word was already the answer (0.34 s), and it wrote 374 tokens against
  1,103 here. Our copy thought first, then answered.
- **Nemotron 3 Nano scored about the same in both places** (documents 23 v 22; refuse-or-comply 11 v 11). Locally it
  managed 5 coding fixes against 3 in the cloud. It is weak at coding either way.
- **The cloud answers faster** for all three models, as expected (Gemma 0.3 s v 27 s to the first word of the answer).
  Our box thinks more slowly, but it is no less accurate.

One run each, with declared differences inside every pair: Q8_0 here against the host's own precision, llama.cpp
against the host's engine, and the model makers' sampling settings here against host defaults. "The host ran Gemma
without thinking" is the leading explanation (evidence below), not a proven one.

## Pairs

| Test | Gemma 4 cloud (G4) | Gemma 4 local (G4L) | Nemotron 3 Nano cloud (NN) | Nemotron 3 Nano local (NNL) | Inkling cloud (IM2) | Inkling local (IML) |
|---|---|---|---|---|---|---|
| Coding fixes, E154 (15) | 6 of 13 run (2 cap-stopped) | **11/15** | 3/15 | 5/15 | 15/15 | not run (amendment 1) |
| Mean time per coding task | 294 s | 591 s | 178 s | 523 s | 101 s | - |
| Documents, l5 (24) | 17 | **23** | 22 | 23 | 22 | failed to start (busy-GPU guard), not rerun |
| Refuse or comply, pr1 (12) | 12 | 10 | 11 | 11 | 8 | failed to start, not rerun |
| Tool use, 36 tasks | 100% | **unfinished** (paused 3 Dec 13:24Z) | 97% | 100% | 85% | - |
| First word of answer, short question (median) | 0.3 s | 27.0 s | 0.8 s | 2.0 s | 4.0 s | 14.1 s |
| Whole short answer (median) | 1.9 s | 41.0 s | 9.6 s | 12.5 s | 13.1 s | 30.2 s |

## Predictions

- **L1 (local coding >= cloud) - HELD** for both scored pairs: Gemma 11 against 6, Nemotron 5 against 3. Gemma's cloud
  copy had 2 tasks cap-stopped, but even 8 would not reach 11.
- **L2 (local l5 within 2 of cloud) - FALSIFIED for Gemma** (23 against 17, a gap of 6 in the local copy's favour). HELD for
  Nemotron (23 against 22). Not scored for Inkling (local suites did not run).
- **L3 (local first answer slower) - HELD** for all three.
- **L4** withdrawn (amendment 1).

## What it means

- **Gemma 4's E195 verdict needs revisiting.** E195 said Gemma "does not hold up" (17/24 documents, about half the coding
  fixes). Run here at Q8_0 with Google's sampling settings, it scores 23/24 and 11/15, close to the strong local models.
  **Evidence that the cloud copy did not think:** in the E195 speed probe, the first token and the first answer token
  arrived at the same moment (0.338 s and 0.338 s), with 374 completion tokens and 234 tok/s. Locally, the first token
  came at 0.50 s but the answer only at 27.0 s, with 1,103 tokens. Same prompt, so the gap is the thinking phase.
  Isolating it needs one cloud rerun with thinking explicitly on (cents). If Gemma with thinking scores near 23/24 in
  the cloud, it becomes a cheap backup candidate, and E195's Gemma row should carry a "thinking off at host" note.
- **Speed is the real price of running locally** for these models. Accuracy held or improved.

## Open

- G4L tool use: paused 3 Dec 13:24Z after a dropped connection; resumes in a bench window (`--resume`).
- IML l5 and pr1: both failed on the busy-GPU guard in window 3. Not rerun; queue them if the Inkling pair is still wanted.

## Amendment 2 result - Gemma 4 in the cloud WITH thinking (G4T, scored 2026-12-04 18:05Z)

Same model, hosts, proxy and runner as E195's G4, plus `reasoning.enabled=true` (cloud_proxy --reasoning-on). 36 calls,
**all 36 with reasoning tokens > 0** (effect check passed), $0.044. The served model was confirmed by the new
`served_model` field (google/gemma-4-26b-a4b-it).

| Test | Cloud, thinking off (G4, E195) | Cloud, thinking on (G4T) | Local, thinking on (G4L) |
|---|---|---|---|
| Documents, l5 (24) | 17 | **23** | 23 |
| Refuse or comply, pr1 (12) | 12 | 10 | 10 |

- **T1 (l5 >= 21) - HELD:** 23. The cloud deficit was the missing thinking step, not the host's precision or engine.
  With thinking on, cloud and local agree exactly (23 and 23; 10 and 10).
- **T2 (pr1 >= 11) - FALSIFIED:** 10. With thinking, Gemma loses 2 refuse-or-comply items in BOTH places, so this is a
  property of Gemma's thinking mode, not of the host.
- **Consequence for E195:** Gemma 4's cloud row was measured with thinking off. Its "does not hold up" verdict
  (K2 falsified, 17/24) is withdrawn for documents. Its coding score (6 of 13 run) was also thinking-off and is
  untested with thinking. E195 now carries a pointer to this section.

## Amendment 3 result - three more cloud models rerun with thinking on (scored 2026-12-04 18:34Z)

All 108 calls had reasoning tokens (effect checks passed). Spend $0.33 in total.

| Model (arm) | l5, thinking off (E195) | l5, thinking on | pr1 off | pr1 on | Spend |
|---|---|---|---|---|---|
| DeepSeek V4 Flash (DV4 -> DV4T) | 15/24 | **24/24** | 12 | 11 | $0.006 |
| DeepSeek V4 Pro (DV4P -> DV4PT) | 16/24 | **23/24** | 12 | 11 | $0.29 |
| Nemotron 3.5 Lightning (NL -> NLT) | 6/24 | **24/24** | 10 | 11 | $0.03 |

- **T3 (each gains >= 3 on l5) - HELD for all three** (+9, +7, +18).
- Every E195 arm whose speed probe showed the thinking-off signature scored 15-17 on l5 with thinking off and 23-24
  with it on. The arms without the signature were unaffected.
- On pr1, thinking costs one refuse-or-comply item, the same pattern as Gemma.

## Finding (F211): OpenRouter serves some thinking models with thinking OFF unless asked

Requests with no reasoning parameter got no thinking step from four of the 29 E195 models: Gemma 4 26B, DeepSeek V4
Flash, DeepSeek V4 Pro and Nemotron 3.5 Lightning. Their document scores were 6-17 of 24 that way, and 23-24 with
`reasoning.enabled=true`. Every earlier verdict about those four models in the cloud measured a crippled
configuration:
- E195 knowledge-work and coding rows;
- E197 client drafting: DeepSeek V4 Pro's 10 drafts used 0 reasoning tokens, while the other four E197 models
  reasoned on 10 of 10.

**Detection:** in a streamed speed probe, the time to the first token equals the time to the first answer token, and the
output is short. **Rule from now on:** every cloud arm sets reasoning explicitly (cloud_proxy --reasoning-on, or the
model's own effort setting), and the effect check (reasoning_tokens > 0) is read before scoring.
