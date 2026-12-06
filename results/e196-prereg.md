<!--
# File: results/e196-prereg.md
# Purpose: Pre-registration for E196 - the local halves of E195's cloud-vs-local pairs: Gemma 4 26B, Nemotron 3 Nano 30B, and Inkling-2-Mini's knowledge-work suites.
# Project: sparkbench | Date: 2026-12-02
#
# Overview: Owner 2026-12-02 chose "Small set, 3 models" for more true cloud-vs-local pairs (rule: REPORT-STANDARD 7).
# Runner tools/run_e154_arms.sh arms G4L NNL IML (bench window: chat down, Claude backup serves). Upstream llama.cpp
# 616c931e4 (2026-11-30), Vulkan, Q8_0 GGUFs. Raw: results/e196/raw/<arm>/. Written before any E196 run.
-->

# E196 PRE-REGISTRATION - the same models on this box as in the cloud

## In plain English

E195 measured these models in the cloud. Here we run them on our own machine with the same tests, so each comes in
two copies: one on rented cloud hardware, one on our box. That is the only fair way to say what running locally
costs or gains. Gemma 4 26B and Nemotron 3 Nano 30B are models a business could run on a box like ours; Inkling-2-Mini
already has local scores on everything except the knowledge-work suites, so it gets those.

## Arms (chat-down windows booked through router; production is off while they run)

| Arm | Model (Q8_0 GGUF, source) | Cloud partner (E195) | Passes |
|---|---|---|---|
| IML | Inkling-2-Mini Q8_0 (ours, E170/E172) | IM2 | speed, knowledge-work suites (l5 pr1 writing mt-l4 mt-long h6-date) |
| G4L | ggml-org/gemma-4-26B-A4B-it-GGUF Q8_0 @ 1ca99aa | G4 | speed, suites, tool use, memory (bank_e170b), E154 coding |
| NNL | ggml-org/NVIDIA-Nemotron-3-Nano-30B-A3B-GGUF Q8_0 @ a0940f0 | NN | speed, suites, tool use, memory, E154 coding |

Engine: `llama-server -c 163840 -fa on -ngl 999 --jinja`, slots auto (E89). The context fits mt-long (137,602 needed).
Speed uses tools/e195_speed.py, the same probe as the cloud (default thinking). Suites, tool use and memory use the
same runners as E195, and so the same temperatures. Coding uses tools/coding_harness.py on the E154 bank,
`--isolate podman`, 1200 s per task, with each model's generation_config sampling: Gemma 4 temperature 1.0, top_p 0.95,
top_k 64; Nemotron 3 Nano temperature 1.0, top_p 1.0. The cloud runs used the host's defaults; that difference is
named in the results.

**Declared differences inside each pair:** precision (local Q8_0 against cloud BF16/FP8/FP4, by host), engine
(llama.cpp Vulkan against the host's stack), and coding sampling (above). One run each.

## Predictions (field: the same score field E195 reports for the cloud partner)

1. **L1:** G4L coding `passed` >= G4's (6, with 3 not run) and NNL >= NN's (3). Q8 on llama.cpp should not lose to
   the hosts.
2. **L2:** each local arm's l5 correct count is within 2 of its cloud partner's.
3. **L3:** local first-answer time (`summary.SHORT.ttft_answer_s` median) is slower than the cloud partner's for all
   three arms.
4. **L4:** NNL memory update exact > NN's 5 (the cloud copy's 5/20 is far below its size class; a host problem is
   suspected).

## Order and windows

IML (about 1 h), then G4L and NNL (about 2.5-3 h each, coding included), in chat-down windows router books around
maeve 23:05Z, fleet 00:20Z, poddy's quiet window 01:15-02:00, sparksynth 02:30-03:30 and the capability index 03:45-06:45Z.
Daytime windows are allowed (owner chose this set knowing it means 6-7 h of chat-down); router picks them.

## Amendment 1 (2026-12-02 12:45Z, owner: "Cut to what pairs best")

Local generation is far slower than planned: Gemma 4 26B Q8_0 on llama.cpp Vulkan decodes at about 25 tok/s and thinks
at length (one writing item reached 18,000 output tokens). The full plan needed about 10-12 h of chat-down against 6-7 h
approved. Window 1 was paused at 12:45Z, during G4L's writing suite; relay restored and verified. G4L had completed
speed, l5 and pr1.
- **Kept:** each arm's E154 coding (first), then l5, pr1 and tool use. Inkling: l5 and pr1 only.
- **Dropped locally:** writing, mt-l4, mt-long, h6-date and memory. The cloud partners keep those scores, unpaired.
- **Order:** window 2 (17:15) NNL; window 3 (20:33) G4L, NNL, IML (finished work skips).
- **Predictions:** L4 (memory) is withdrawn. L2 stands on l5. L1 and L3 unchanged.
- **IML:** its suites failed at 09:16Z on the busy-GPU guard (fixed a2cd9506) and rerun in window 3.

## Amendment 2 (2026-12-04 ~18:40Z, before the run) - Gemma 4 in the cloud with thinking ON

Trigger: E196 results. The E195 cloud copy of Gemma (G4) apparently answered without thinking: ttft_any = ttft_answer
= 0.338 s and 374 tokens, against 1,103 tokens and a 27 s thinking phase locally. Our requests set no reasoning
parameter, and the host's default is evidently off. Arm **G4T**: the same model (google/gemma-4-26b-a4b-it), the same
pinned ZDR hosts (PrimeIntellect, Io Net), the same proxy and runner as results/e195/kw.sh, plus
`cloud_proxy.py --reasoning-on`, which sends `reasoning.enabled=true`. Suites l5 and pr1 only. Ceiling $0.20, charged
to E195's cloud cap ($42.64 of $60 spent by ledger sum at 18:35Z). Raw: results/e196/g4t/.

- **T1** (field: l5 `correct`): G4T >= 21 of 24 (cloud without thinking 17, local with thinking 23).
- **T2** (field: pr1 `correct`): G4T >= 11 of 12.
- **Effect check:** the proxy ledger must show reasoning_tokens > 0 on most calls. Otherwise the switch did not reach the
  model, and T1/T2 are not scored.

## Amendment 3 (2026-12-04 ~18:10Z, before the runs) - the other E195 arms that answered without thinking

Trigger: G4T confirmed the thinking-off cause for Gemma (l5 17 -> 23). The same signature (ttft_any = ttft_answer,
short output) appears in three more E195 speed probes: DV4 deepseek/deepseek-v4-flash (0.61 = 0.61 s, 430 tokens,
l5 15/24), DV4P deepseek/deepseek-v4-pro (0.76 = 0.76 s, 386 tokens, l5 16/24) and NL nvidia/nemotron-3.5-lightning
(0.47 = 0.47 s, 363 tokens, l5 6/24). Arms DV4T, DV4PT and NLT: same model, same hosts as E195 (DeepInfra for DV4;
DeepInfra,Relace for DV4P; DeepInfra,Fireworks for NL), the same runner, `--reasoning-on`, l5 and pr1 only.
Ceilings: $0.40 / $1.50 / $0.20, charged to E195's cloud cap ($42.69 of $60 after G4T). Raw: results/e196/<arm>/.

- **Effect check first:** most calls must show reasoning_tokens > 0. If a model has no thinking mode, that arm is
  reported as "no thinking mode" and not scored. Its E195 row then stands as measured.
- **T3** (field: l5 `correct`): each arm that passes the effect check gains >= 3 over its E195 score.
