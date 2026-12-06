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

## Amendment 3c (2026-12-02 ~03:30Z, before any of these runs): complete the TRUE cloud-vs-local pairs

Owner, 2026-12-02: "True cloud v local comparisons are super important. Document appropriately." A true pair is the
SAME model (same weights family and size) on the SAME instrument, run once on this box and once in the cloud. It is
the only evidence for what running locally costs or gains. Everything else (a different model at a similar size) is
labelled "different models" and makes no cloud-vs-local claim. Runner results/e195/r3pairs.sh (code_arm unchanged
from r3.sh, plus a per-item task timeout set to the local run's), same $27 guard, run alongside the other queues.

| Pair | Local run | Cloud run added here | Cap |
|---|---|---|---|
| Qwen3.8 27B | E154 T27 (UD-IQ4_XS, Talus): 15/15 | Q27 on the E154 bank (Nebius, Cerebras) | $2.00 |
| Qwen3-Coder 30B A3B | E154 Q (Q4_K_M, llama.cpp): 11/15 | QC30 on E154 (Amazon Bedrock) | $0.60 |
| Qwen3-Coder-Next | E154 QN (Q4_K_M, llama.cpp): 12/15 | QCN on E154 (Parasail) | $0.80 |
| Ling-3.2-air | E176 LG (Q3_K_M, llama.cpp): 1/15, time-limited | L32 on E154 (Featherless) | $1.00 |
| Qwen3.8 Flash-Next (production) | E167 H (Halogen): 5/10 at 3600 s a task | Q38F on the E167 bank at 3600 s, regardless of its E154 gate | $2.00 |

Pairs already covered by amendment 3: Flash-Next (Q38F: speed, tool use, memory, knowledge work, E154) and
Inkling-2-Mini (IM2: all of those, E154). The Hy4-Flash pair (local E171, 3/10 on E167) is covered by amendment 3's
E167 rule (HF qualified at 15/15), at 1800 s a task, not the local 3600 s. Any task that hits 1800 s is reported.
No pair is possible for GLM-5.3-Flash (local E155 ran only 4 of 10 tasks), DeepSeek-V4.1-Flash (local never ran) or
Nemotron-3.5-Super (local never ran; the cloud NS arm is Nemotron 3 Super, not 3.5).

**P-pairs prediction (field: `passed` count per pair):** in at least 3 of the 6 coding pairs, the cloud copy scores
higher than the local copy. Reason: the cloud copies run at FP8/BF16 against local Q3-Q4 quantisation, and on hosts
without our engines' quirks. A local copy that matches its cloud copy is evidence that quantisation costs nothing on
that task.

## Deviation (2026-12-02 03:29Z): tool-use harness crash on a wrongly typed argument

Ling 3.0 Flash (LF) sent `body_paragraphs` as an integer, and tools/tooluse_harness_v2.py crashed (TypeError) instead
of returning the error to the model. Fixed: a wrongly typed argument (body_paragraphs or rows not a list, or argument
JSON that is not an object) now goes back to the model as "ERROR: ...", like any other bad argument. No earlier arm
reached these paths (it would have crashed), so no earlier score changes. LF's tool use is rerun with the fixed
harness (`r3eval.sh 8198 LF` after the 8198 queue, resumable).

## Amendment 3d (2026-12-02 ~04:05Z): finish the Qwen3.8 27B pair

Q27 reached its $2.00 cap on task 11 of the E154 bank, with 10 of 10 run passing and 5 not run (about $0.20 a fix:
$3/M output and 8-36K output tokens a task). Without the last five the pair is incomplete, so Q27 gets a top-up of
+$1.20 on the same bank (same harness and timeout), after the pairs queue, under the same $27 guard.

## Amendment 3e (2026-12-02 ~04:30Z): is it the host or the sampling? A controlled rerun of the two Coder pairs

Two pairs went sharply against the cloud: Qwen3-Coder 30B, 4/15 in the cloud against 11/15 locally, and
Qwen3-Coder-Next, 5 passes in the cloud (4 tasks not run) against 12/15 locally. The Inkling and Qwen3.8 27B pairs
tied. The runs differ in two ways besides precision:
1. Sampling. Local used each model card's settings: Qwen3-Coder 30B temperature 0.7, top_p 0.8, top_k 20; Coder-Next
   temperature 1.0, top_p 0.95, top_k 40. Cloud used the host's defaults.
2. The host's template and tool-call handling.
Arms QC30S and QCNS rerun the same two models on the same hosts with the LOCAL runs' sampling (`--sampling` as in
tools/run_e154_arms.sh `sampling()` Q and QN), caps $0.60 and $1.20, after the Q27 top-up, under the same $27 guard.
- **Field:** `passed` per arm.
- **Prediction PS:** each S arm scores at least 3 more than its default-sampling arm.
- **Reading:** if the S arms recover to within 2 of local, sampling explains the gap; if they stay low, the host does.

## Amendment 3f (2026-12-02 ~10:20Z): the Qwen3.8 Flash cloud coding runs are VOID (host rate limit), rerun alone

Q38F's E154 (4/15) and E167 (0/10) runs met HTTP 429 from Featherless, its only ZDR host, about 130 times (31 + 96 in
the harness logs). The harness scored them as model errors after two quick retries; 25 of 25 tasks ended
`model-error` or after 0-3 turns. Featherless limits concurrent requests, and the eval queue was running Q38F's suites
on the same host at the same time. These results say nothing about the model, and they are moved out of the scored
tree (results/e195/transcripts/void-429-*). Fix: tools/coding_harness.py retries a rate limit up to 8 times with 15-60 s
waits (other transient errors unchanged). Rerun: E154 and E167 for Q38F with the fixed harness, after Q38F's eval
suites finish, with nothing else on that host. Caps +$1.20 and +$2.00, same $27 guard, E167 at 3600 s a task (the
local pair's timeout).

## Amendment 3g (2026-12-02 ~13:30Z): budget headroom to EUR 30, and the hard bank for the 15/15 cheap arms

Hy4-Flash (HF) solved the E167 bank 10/10 for $0.23 (median 784 s a task). GPT-6.1 Sol did 10/10 for $1.95, and local
production scores 5/10. The amendment-3 code queue then reached the $27 guard at $25.54 and skipped every other E167
run and all flagship coding. The owner's budget is EUR 30, held as $30 for safety; EUR 30 is about USD 32 or more,
so the guard for two follow-on queues only (the Q38F rerun, then E167 for the 15/15 cheap arms) is raised to $31,
still within the owner's budget. The eval queue keeps its $27 guard.
- **Hard-bank arms, cheapest first:** IM2, IS2, MMF, GF, DF; +$1.00 each, 3600 s a task. Runner results/e195/r3hard.sh.
- **Prediction S3** (no arm matches GPT-6.1 Sol's 10/10 on E167) is already FALSIFIED by HF.

## Amendment 3h (2026-12-02 ~13:40Z): owner raised today's budget to EUR 40

Held as USD 40 hard, so the guard is $38 in the follow-on runners. The running :8198 eval queue keeps its parsed $27
guard and will skip the flagships. results/e195/r3next.sh then (1) reruns r3eval.sh 8198 over every remaining arm (the
skipped flagships, plus the owed LF/NN/Q9/Q38F reruns; finished suites skip), and (2) after the Q38F rerun and the
hard-bank queue, runs E154 coding for the flagships, cheapest first (+$3.00 each), until the guard stops it.

## Amendment 3f result (2026-12-02 ~13:50Z): the Q38F pair cannot be run on a ZDR host

The rerun with 8 rate-limit retries (15-60 s waits) still met 123 HTTP 429s from Featherless, with no other E195
traffic on that host, and 11 of 11 tasks ended at 0-4 turns. Featherless is the only ZDR host for qwen/qwen3.8-flash
and cannot sustain an agent's request rate. The rerun was stopped and its files moved to
results/e195/coding/void-429/e154-Q38F-rerun. **The production model's cloud coding pair is NOT RUN (host capacity)**;
its eval suites (speed, memory, tool use, knowledge work) stand where they completed. This is itself a renting
finding: a model's only private host may not handle real agent workloads.

## Amendment 3i (2026-12-02 ~14:15Z): owner budget EUR 50 today, shared with E197

Held as USD 50 hard. E197 (open models against GPT-6.1 Sol on drafting) is capped at $17.50 worst case, so E195's
guard in the follow-on runners is $32.50. The running eval queue keeps its parsed $27.
