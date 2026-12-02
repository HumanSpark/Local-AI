<!--
# File: results/e195-amendment-3.md
# Purpose: E195 amendment 3 - budget raised to EUR 30; more open-weights models (cheapest first, then flagships), top-ups and the hard coding bank.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Owner 2026-12-01 ~23:00Z: "I'm raising the total budget to EUR 30 to allow you to run any other tests that
# you see fit, particularly on the lowest of the low-cost models. I want to understand what is the state of the art of
# the open weights models at the moment." Earlier files are not edited. Runner results/e195/r3.sh (queues `eval` and
# `code`), arm list results/e195/arms3.txt. Written before any amendment-3 call; $7.80 spent at the time.
-->

# E195 AMENDMENT 3 - the state of open-weights models, cheapest first

## In plain English

We add 18 more open-weights models available on zero-data-retention hosts. First come 11 cheap ones ($0.09-$0.50 per
million output tokens), then 7 flagships ($0.78-$3.50). Each gets the same tests as before: speed, tool use, memory
notes and the light knowledge-work set. The cheap ones also get the 15 everyday coding fixes. Any model that solves 14
or more of those 15 then gets the hard 10-task coding bank, where GPT-6.1 Sol scored 10/10 and our best local setup
5/10 (E167, carried forward). Flagships get coding last, if money is left. Nothing starts unless it fits inside the
budget.

## Budget

EUR 30 is held as **$30 hard** (USD ledgers, and $30 is below EUR 30). The runner refuses to start any arm or item when
total E195 spend plus that item's cap would exceed **$27.00**. That leaves $3 for the queues that run at the same time:
amendment 1b's coding run, amendment 2's last arm, and the two amendment-3 queues. Caps are per item, in
results/e195/arms3.txt.

## New arms (results/e195/arms3.txt; prices are the cheapest ZDR host's $/M in / out on 2026-12-01)

| Arm | Model | Hosts | Price | Tier |
|---|---|---|---|---|
| GO20 | openai/gpt-oss-20b | DeepInfra, CoreWeave | 0.02 / 0.09 | cheap |
| Q9 | qwen/qwen3.5-9b | DeepInfra, PrimeIntellect | 0.08 / 0.12 | cheap |
| IM2 | thinkingmachines/inkling-2-mini | PrimeIntellect, Io Net | 0.04 / 0.15 | cheap (same model as local Inkling-2-Mini) |
| DV4 | deepseek/deepseek-v4-flash | DeepInfra, Wafer | 0.07 / 0.14 | cheap |
| LF | inclusionai/ling-3.0-flash | DeepInfra | 0.06 / 0.18 | cheap |
| NN | nvidia/nemotron-3-nano-30b-a3b | Nebius | 0.06 / 0.24 | cheap |
| IS2 | thinkingmachines/inkling-2-small | PrimeIntellect, Cloudflare | 0.07 / 0.25 | cheap |
| MMF | xiaomi/mimo-v2.6-flash | DeepInfra, Cohere | 0.14 / 0.28 | cheap |
| NS | nvidia/nemotron-3-super-120b-a12b | DeepInfra | 0.06 / 0.32 | cheap (local NM in E166/E167 is this model) |
| Q36 | qwen/qwen3.6-35b-a3b | PrimeIntellect, DeepInfra | 0.05 / 0.40 | cheap |
| Q38F | qwen/qwen3.8-flash | Featherless | 0.15 / 0.50 | cheap (relation to production's Flash-Next unconfirmed) |
| MMP | xiaomi/mimo-v2.6-pro | DeepInfra | 0.39 / 0.78 | flagship |
| MM3 | minimax/minimax-m3 | DeepInfra, Parasail | 0.22 / 0.88 | flagship |
| DV4P | deepseek/deepseek-v4-pro | DeepInfra, Relace | 1.04 / 2.08 | flagship |
| Q397 | qwen/qwen3.5-397b-a17b | DeepInfra, Parasail | 0.45 / 3.00 | flagship |
| ML4 | mistralai/mistral-large-4-0 | Mistral (EU) | 0.70 / 2.10 | flagship |
| HY4 | tencent/hy4 | DeepInfra, Together | 0.83 / 2.50 | flagship |
| NU | nvidia/nemotron-3-ultra-550b-a55b | DeepInfra, CoreWeave | 0.50 / 2.15 | flagship |

## Procedure (unchanged instruments; see the prereg and amendments 1-2)

- **eval queue (proxy on :8197, --ctx 262144):**
  1. Rerun mt-long for the nine amendment-2 arms (that deviation is already declared).
  2. Then each new arm in table order: speed, memory (bank_e170b), tool use (E33 v3, 36 x 3) and the light
     knowledge-work set.
- **code queue (after amendment 1b's run ends):**
  1. G4's three cap-stopped E154 fixes.
  2. The E154 bank for each cheap new arm.
  3. Top-ups for GF, GO, MF and DF if their caps stopped them.
  4. The E167 hard bank (10 tasks, 1800 s per task) for every arm at 14/15 or better on E154.
  5. Flagship E154 coding last.
  Flagships reach E167 only if a later amendment adds it.
- Same request body as amendment 1: ZDR, data_collection deny, pinned hosts, no fallbacks, provider-default sampling
  and thinking.

## Predictions (each names its field)

1. **S1:** at least one cheap new arm reaches tool use >= 0.95 AND memory update exact >= 18 (the P1 margins).
2. **S2:** at least one arm priced at or under $0.50/M output passes >= 14/15 on E154 (`passed` true). HF already
   has 15/15; S2 is scored on the new arms only.
3. **S3:** no arm that reaches E167 matches GPT-6.1 Sol's 10/10 (`passed` count on results/e195/coding/e167/<arm>).
4. **S4:** IM2 (cloud Inkling-2-Mini) scores within 2 of local Inkling's best memory result (UV 18/20, E187) and within
   0.05 of local IF's tool use (0.889, E186).

## Reporting

One table per instrument with all E195 arms. The local comparison follows REPORT-STANDARD rules 4 and 6: same bank
only, and carried references labelled. Any item the budget guard skipped is listed as NOT RUN (budget).

## Amendment 3a (2026-12-01 ~23:20Z, before any amendment-3 arm ran): Ergo added, Ernie 5.5 excluded

The owner passed on leads from X and the Strix Halo chat (scouting/REGISTER.md rows of 2026-12-01).
- **ERGO** `amazon/ergo-1.0` (1.1T / 55B active, open weights, Amazon Ergo Open-Weights License) is added as the last
  flagship arm: hosts Amazon Bedrock, then Morph (fp4); $1.00 / $3.00 per M; eval cap $1.50, coding cap $3.50. It
  is appended to arms3.txt, so it runs after NU. Both queues read arms3.txt when they start, so the queues are
  restarted (resumable) after they finish, to pick it up.
- **Ernie 5.5** is excluded. OpenRouter lists only a free endpoint with no ZDR host, and ZDR is a hard requirement.

## Amendment 3b (2026-12-02 ~02:20Z): two eval queues side by side

Q9 (qwen3.5-9b) thinks at length: 81 s for a short answer, and about 70 s per memory task. Its full eval would
have held the other 17 new arms for hours. The eval queue was stopped mid-Q9 (memory is resumable per task) and
replaced by results/e195/r3eval.sh. That is r3.sh's functions, guard and outputs copied unchanged; only the proxy port
and the arm list differ. It runs Q9 alone on :8197, and the other 17 arms (ERGO included, so no rerun is needed for
its eval) in file order on :8198. The budget guard counts both. The code queue (r3.sh code) is unchanged.
