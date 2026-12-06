<!--
# File: results/e197-prereg.md
# Purpose: Pre-registration for E197 - do the best open-weights models match GPT-6.1 Sol on client drafting, judged blind like E162?
# Project: sparkbench | Date: 2026-12-02
#
# Overview: Owner 2026-12-02: "Do we have anything that can match Sol, Astra, Opus, Fable?" on knowledge work, and
# chose "Yes, plus a flagship". Like for like with E162 is the overriding rule (owner: "measuring like for like,
# apples with apples"). Runner tools/run_e162.py --out-dir results/e197/drafting (OPEN arms through tools/cloud_proxy.py,
# --zdr). Written before any E197 call.
-->

# E197 PRE-REGISTRATION - open-weights models against GPT-6.1 Sol on client drafting

## In plain English

In November, GPT-6.1 Sol beat our local model on ten client-style writing jobs, judged blind by two AI judges from
other companies. The gap was accuracy (promises and judgements the brief did not support), not polish. Now the best
open models from the cloud survey do the same ten jobs, and the same two judges compare each of them with Sol's
drafts, without knowing which is which.

## Arms

| Arm | Model | Hosts (ZDR) |
|---|---|---|
| HF | tencent/hy4-flash | Pearl Research, Fireworks |
| DF | deepseek/deepseek-v4.1-flash-1017 | Nebius, Mistral |
| MMF | xiaomi/mimo-v2.6-flash | DeepInfra, Cohere |
| GF | z-ai/glm-5.3-flash | Nebius, Mistral |
| DV4P | deepseek/deepseek-v4-pro (flagship) | DeepInfra, Relace |
| G | GPT-6.1 Sol: E162's drafts of 2026-11-15, reused unchanged | - |

## Like for like with E162 (what is held fixed)

- The same ten tasks (spikes/client-tasks/tasks.py), the task prompt as the only user message, temperature 0.
- The same output cap as Sol's arm: max_tokens 16,000. Reasoning is the provider default, as Sol's was.
- The same two judges (x-ai/grok-4.7 and moonshotai/kimi-k3.1-pro, neither from a contestant's family), the same
  rubric and parser (tools/judge_writing_pairwise.py), both orders, and a pair decided only when both orders agree.
- The same mechanical checker for every draft, G's included: CHECKER_VERSION 2026-11-17.1 (E165 audit), re-run on all.
- **Not identical, and declared:** Sol's drafts are from 15 Nov; the open drafts are from today. A draft cut off at
  16,000 tokens is reported as incomplete, never re-asked with a bigger cap.
- **Pairs:** each open arm against G only (5 pairs x 10 tasks x 2 orders x 2 judges = 200 judge calls). Open
  against production (L) is not judged, for cost; E162 already has L against G.

## Budget

Drafting through the proxy at $1.00 per arm (DV4P $1.50), so $5.50 at most. Each judge call (one judge, one pair, 20
verdicts) is capped at $1.20 (E162's judges cost about $0.04 a verdict), so $12 at most. E197 worst case is $17.50.
E195's guard is lowered to $32.50, so the worst case for both stays inside the owner's EUR 50, held as USD 50.

## Predictions (field: judge-<slug>.json tally, net wins for the open arm over G, per judge)

1. **D1:** no open arm beats G with both judges (net > 0 under both).
2. **D2:** at least one open arm is within 3 net of G under both judges (G beat production by 7-9 in E162).
3. **D3:** the open arms' mechanical flags (grade.json: trap hits plus fabrication candidates) are no worse than G's.

## Amendment 1 (2026-12-02 ~16:15Z, before HF/GF judging): incomplete drafts, Kimi empty replies, budget

- HF has 9 of 10 complete drafts and GF 8 of 10; the rest hit the 16,000-token cap (finish_reason length). As
  pre-registered, they are not re-asked. The judge now runs with `--skip-missing`: the judges see only tasks where both
  arms have a complete draft, and **each incomplete draft is scored as a loss to G** in the results (the client got
  nothing). This is the conservative reading.
- Kimi returned empty replies on part of DF, MMF and DV4P (as in E162). The E162 amendment-1 rule applies unchanged:
  `--redo-empty` re-asks each empty side at most once, with the same prompt and order; nothing else changes.
- Budget: the owner added $20 (total held as USD 70). E197 may use up to $20 in total; E195's guard is now $50.

## Amendment 2 (2026-12-02 ~19:15Z, before any Astra call): frontier arm A = GPT-6.2 Astra

- Owner 19:05Z: "Astra" in the E197 question is "ChatGPT 6.1 Astral (bigger than Sol)" and gets a frontier row.
  OpenRouter lists no 6.1 Astra/Astral; arm **A = openai/gpt-6.2-astra** ($8/$40 per M tokens, 4x Sol), confirmed by
  the owner. Drafted exactly as G was: tools/cloud_client direct (not the ZDR proxy), provider default reasoning,
  max_tokens 16,000, temperature 0, same ten tasks. Declared difference: Sol's drafts are from 15 Nov, A's from today.
- Pairs: A vs G, then A vs each open arm (HF DF MMF GF DV4P), both judges, `--skip-missing`, then Kimi `--redo-empty`.
  Each judge call is capped at $1.00. Arm A in total: $12 at most (drafting $0.50 + 12 judge calls).
- **Predictions (field: judge-<slug>.json tally, net wins for A, per judge):**
  - **A1:** A beats G under both judges (net > 0 under both).
  - **A2:** A beats every open arm under both judges, each by a margin at least as large as G's margin over that arm.
  - **A3:** A's mechanical flags (grade.json trap hits plus fabrication candidates) are no worse than G's.
