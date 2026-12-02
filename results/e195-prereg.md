<!--
# File: results/e195-prereg.md
# Purpose: Pre-registration for E195 - a cheaper zero-data-retention OpenRouter backup than Kimi K3, open-weights only.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Owner 2026-12-01: "reduce our costs on OpenRouter without bringing the quality down", budget $15, open-weights,
# ZDR required, EU hosting preferred. Ten arms through tools/cloud_proxy.py (--zdr, --provider pinned, no fallbacks),
# run cheapest first (owner: "test in order of cost"). Runner results/e195/run.sh. STATUS: FROZEN before any E195 call.
-->

# E195 PRE-REGISTRATION - a cheaper cloud backup model

## In plain English

Our cloud backup, used when the local model is busy, is Kimi K3. At zero-data-retention hosts it costs $3 per million
tokens in and $15 out. This tests nine cheaper open-weights models against it on three things a backup needs: speed, using
tools correctly and keeping memory notes right. If a model several times cheaper matches Kimi on both accuracy tests, it
is a candidate to replace it. The cheapest models run first, so the budget cannot be spent on the dear ones before the
cheap ones are known.

## Arms (run in this order; prices are the pinned hosts' ZDR list prices, $ per million tokens in / out, 2026-12-01)

| Arm | Model (OpenRouter id) | Pinned hosts, in order | Price | USD ceiling |
|---|---|---|---|---|
| NL | nvidia/nemotron-3.5-lightning | DeepInfra, Fireworks | 0.06 / 0.16 | 0.60 |
| G4 | google/gemma-4-26b-a4b-it | PrimeIntellect, Io Net | 0.05 / 0.18 | 0.60 |
| HF | tencent/hy4-flash | Pearl Research, Fireworks | 0.05 / 0.20 | 0.60 |
| GF | z-ai/glm-5.3-flash | Nebius, Mistral | 0.15 / 0.50 | 0.60 |
| GO | openai/gpt-oss-120b | Nebius, Together | 0.15 / 0.60 | 0.60 |
| MF | minimax/minimax-m3.1-flash | Nebius, Together | 0.15 / 0.60 | 0.60 |
| DF | deepseek/deepseek-v4.1-flash-1017 | Nebius, Mistral | 0.30 / 1.20 | 1.00 |
| Q27 | qwen/qwen3.8-27b | Nebius, Cerebras | 0.45 / 3.00 | 1.20 |
| G53 | z-ai/glm-5.3 | Nebius, Mistral | 1.40 / 4.40 | 2.00 |
| K3 | moonshotai/kimi-k3 (current backup, reference) | Nebius, Together | 3.00 / 15.00 | 3.50 |

Ceilings sum to $11.30 of the $15. The $3.70 left is held for a coding pass (amendment, declared before it runs).
A ceiling hit stops that arm loudly (HTTP 402) and the runner moves to the next arm; the arm is reported incomplete.

## Passes per arm (default thinking; the model's own default, as a backup would be called)

1. **Speed:** tools/e195_speed.py, 3 repeats each of SHORT (300-word answer), DOC8K and DOC32K (public Local-AI
   FINDINGS.md slices, 150-word summary) -> `results/e195/raw/<arm>/speed.json`.
2. **Memory-keeping:** tools/run_e170.py on spikes/memory-tasks/bank_e170b.json (50 synthetic jobs) ->
   `results/e195/memory/out-<arm>.json`, graded with `run_e170.py grade` -> `results/e195/memory/score.json`.
3. **Tool use:** tools/tooluse_harness_v2.py, 12 tasks x 3 runs, max 4 rounds, 32768 max tokens ->
   `results/tool-use/E33-results-e195-<arm>.json`; mean success as scored for E186/E193.

Nothing private is sent: the memory bank is generated from a seed, the tool-use tasks are synthetic and went to the
cloud before (E164), and the speed text is already public.

## Predictions (each names its field)

1. **P1 a budget model holds quality:** at least one arm priced at or under $0.60/M output has tool-use mean success
   (E33-results-e195-<arm>.json) >= K3's - 0.05 AND memory update exact (`score.json` arms.<arm>.update.exact) >= K3's - 2.
2. **P2 DeepSeek V4.1 Flash holds quality:** DF meets both margins in P1.
3. **P3 the reference is the slowest to answer:** K3 has the highest median `summary.SHORT.ttft_answer_s` of the arms
   that complete speed.
4. **P4 cost:** every arm that meets P1's margins has a ledger total (`results/e195/ledger/<arm>.jsonl`, sum of
   cost_usd) under 25% of K3's for the same three passes.

## Decision rule

A replacement candidate meets both P1 margins against K3. Among candidates, the cheapest by ledger total is
recommended, with speed as the tie-break. Switching the backup is the owner's decision. One run per arm: a one-task
gap is within noise, and the report says so.
