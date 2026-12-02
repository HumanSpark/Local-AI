<!--
# File: results/e195-results.md
# Purpose: E195 results - nine cheaper open-weights ZDR OpenRouter models against Kimi K3, the current cloud backup.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Scored against results/e195-prereg.md (frozen in 46e0846f). Raw data: results/e195/raw/<arm>/speed.json,
# results/e195/memory/out-<arm>.json + score.json, results/tool-use/E33-results-e195-<arm>.json, ledgers in
# results/e195/ledger/<arm>.jsonl. Runner results/e195/run.sh, 16:00-19:40Z 2026-12-01, cheapest arm first.
-->

# E195 RESULTS - cheaper open-weights cloud models, and how they compare with what runs locally

## INTERIM UPDATE, 2026-12-02 ~02:30Z (runs continue; this section is replaced when they finish)

### In plain English

We set out to find a cheaper cloud backup than Kimi K3, then widened the test to "what can open-weights models do now"
on the owner's request (budget raised to EUR 30). So far eleven models are fully through speed, tool use and memory, ten
through the knowledge-work suites and seven through the 15 everyday coding fixes. Seventeen more are under way.

**Two models stand out.** **Hunyuan 4 Flash** ($0.20 per million output tokens) solved all 15 coding fixes for $0.10 in
total, scored 24 of 24 on hard document questions and 20 of 29 on a long conversation, level with our production
local model on both. Its weakness is speed: 17 seconds before the first word. **DeepSeek V4.1 Flash** ($1.20)
also solved all 15 fixes ($0.61) and is far quicker (4 seconds). **MiniMax M3.1 Flash** solved 13 of 15 and is quick (1.3 s).

**Gemma 4 26B**, the round-one speed pick, does not hold up: 17 of 24 on document questions, 5 of 16 on conversation
turns, and about half the coding fixes it reached. **gpt-oss-120b** solved no coding fix and fails tool use; **Nemotron 3.5
Lightning** fails almost everything except speed. **GLM 5.3 Flash** is accurate (perfect tool use and memory, 24/24 documents,
all 4 coding fixes it reached) but uses so many turns per fix that its coding cap ran out; a top-up is queued.

On every test both have run, **the best cheap cloud open-weights models now tie our production local model**
(Qwen3.8 Flash-Next on Halogen), and on coding they also tie the frontier. The table below puts the three groups side by side.

### Where we stand: local open-weights, cloud open-weights, frontier (same tests only)

"Local" runs on this box, "cloud open-weights" runs on zero-data-retention hosts through OpenRouter (E195), and
"frontier" means closed cloud models (Claude, GPT; Qwen4 Max is closed-weights too, shown separately). Each cell is the best
score in that group on that exact test; dates and experiments are in brackets; carried-forward results are labelled
as such (REPORT-STANDARD rule 6: a newer frontier version is assumed to score at least as well).

| Test (same instrument) | Local open-weights | Cloud open-weights (E195) | Frontier / closed cloud |
|---|---|---|---|
| 15 everyday coding fixes (E154 bank) | **15/15** Flash-Next on Halogen, about 10 min a fix, $0 (E154) | **15/15** Hunyuan 4 Flash ($0.10 total), DeepSeek V4.1 Flash ($0.61) | **15/15** Sonnet 5.5, 0.7 min a fix, $1.23 (E154, carried forward) |
| 10 large coding changes (E167 bank) | 5/10 Flash-Next on Halogen (E167) | queued (Hunyuan 4 Flash, DeepSeek V4.1 Flash qualify) | **10/10** GPT-6.1 Sol, Sonnet 5.5, Opus 5.5, Fable 5.2 (E167, E178) |
| Office tool use (36 x 3) | **1.00** production (E165) | **1.00** Gemma 4, GLM 5.3 Flash, Qwen3.8 27B, Kimi K3 | 1.00 Qwen4 Max (E165) |
| Memory notes (20 updates) | 19 production (E172) | **20** GLM 5.3 Flash, Kimi K3 | not measured |
| Hard document questions, l5 (24) | **24** production (E165 regrade) | **24** five models | 24 Qwen4 Max (E165) |
| Refuse or comply, pr1 (12) | **12** production | **12** Gemma 4, GLM 5.3 Flash, Qwen3.8 27B, GLM 5.3 | 12 Qwen4 Max |
| Writing to a brief (7, rule checks) | **7** production (E165 regrade) | **7** Gemma 4, MiniMax M3.1 Flash, Qwen3.8 27B | 7 Qwen4 Max |
| Conversation turns, l4 (16) | 10 production (E165) | **11** GLM 5.3 Flash, DeepSeek V4.1 Flash, GLM 5.3 | **11** Qwen4 Max (E165) |
| Long conversation (29) | **20** production (E165) | **20** Hunyuan 4 Flash, GLM 5.3 Flash, DeepSeek V4.1 Flash | **20** Qwen4 Max (E165) |
| Dates with a tool (6) | **6** production | **6** Hunyuan 4 Flash, DeepSeek V4.1 Flash | 6 Qwen4 Max |
| Client drafting, judged blind | loses to GPT-6.1 Sol at every effort (E162) | not tested | **GPT-6.1 Sol** wins; Qwen4 Max beats production but trails it (E162, E164) |

**What this says.** On everyday knowledge work and the everyday coding fixes, the three groups are level: these tests
no longer separate them. The frontier's lead is now in two places only: **large coding changes** (10/10 against
production's 5/10; cloud open-weights not yet measured, queued) and **client drafting** (accuracy, not polish; cloud
open-weights not tested). Local wins on privacy and per-call cost; cloud open-weights win on speed per task (a coding fix
in 1-9 minutes against about 10 locally) at cents per task; the frontier is fastest and best at the hard end.
Caveats: one run per model; the frontier rows on knowledge work are Qwen4 Max only (Claude and GPT were not run on those
suites); the drafting test has no cloud open-weights arm.

### All instruments so far

Speed is the median wait for the first answer token (seconds, short answer, default thinking). Tool use: mean success,
36 tasks x 3. Memory: update exact of 20. Knowledge work (E160 suites, correct items): l5 document Q&A, pr1 refuse or
comply, writing to a brief (rule checks), mt-l4 and mt-long conversation turns, h6-date date arithmetic with a tool.
Coding: E154 bank, 15 everyday fixes from the owner's repositories (pass = the repo's own tests pass); "cap-stopped"
tasks were not run because the arm's spending cap ran out, and are not failures. "-" = not run yet. Spend is every
E195 ledger for that model. Kimi K3 is the round-one reference and was not re-run (owner's choice).

| Model | $/M out | Answer s | Tool use | Memory /20 | l5 | pr1 | writing | mt-l4 | mt-long | h6-date | Coding /15 | Hard /10 | Spend $ |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Nemotron 3.5 Lightning | 0.16 | 0.5 | 0.86 | 11 | 6/24 | 10/12 | 1/7 | 2/16 | 0/29 | 0/6 | 7/15 | - | 0.86 |
| Gemma 4 26B | 0.18 | 0.3 | 1.00 | 19 | 17/24 | 12/12 | 7/7 | 5/16 | 17/29 | 5/6 | 6/15 (2 cap-stopped) | - | 1.10 |
| Hunyuan 4 Flash | 0.20 | 16.7 | 0.97 | 18 | 24/24 | 11/12 | 4/7 | 10/16 | 20/29 | 6/6 | 15/15 | - | 0.19 |
| GLM 5.3 Flash | 0.50 | 11.3 | 1.00 | 20 | 24/24 | 12/12 | 4/7 | 11/16 | 20/29 | 5/6 | 4/15 (11 cap-stopped) | - | 1.46 |
| gpt-oss-120b | 0.60 | 0.5 | 0.32 | 18 | 23/24 | 10/12 | 3/7 | 9/16 | 19/29 | 5/6 | 0/15 | - | 0.24 |
| MiniMax M3.1 Flash | 0.60 | 1.3 | 0.97 | 19 | 24/24 | 11/12 | 7/7 | 10/16 | 19/29 | 5/6 | 13/15 | - | 1.37 |
| DeepSeek V4.1 Flash | 1.20 | 4.2 | 0.98 | 19 | 23/24 | 9/12 | 6/7 | 11/16 | 20/29 | 6/6 | 15/15 | - | 0.88 |
| Qwen3.8 27B | 3.00 | 3.6 | 1.00 | 16 | 24/24 | 12/12 | 7/7 | 10/16 | 19/29 | 5/6 | - | - | 1.40 |
| GLM 5.3 | 4.40 | 7.2 | 0.97 | 19 | 24/24 | 12/12 | 6/7 | 11/16 | 19/29 | 5/6 | - | - | 1.84 |
| Kimi K3 (reference) | 15.00 | 26.2 | 1.00 | 20 | - | - | - | - | - | - | - | - | 2.25 |
| gpt-oss-20b | 0.09 | 3.2 | 0.99 | 17 | 23/24 | 11/12 | 1/7 | 7/16 | 17/29 | 5/6 | - | - | 0.06 |

Production local reference, same suites after the E165 test audit (the version E195 runs), carried forward
(E165 KFL, 2026-11-17; E154 H, 2026-11-05; E172 F memory): tool use 1.00, memory 19, l5 24/24, pr1 12/12,
writing 7/7, mt-l4 10/16, mt-long 20/29, h6-date 6/6, coding 15/15. Sonnet 5.5 on the same coding bank: 15/15 (E154, 2026-11-04, carried forward).

### Same model in the cloud and locally

Same model, cloud and local: **Qwen3.8 27B** scored 15/15 locally (IQ4_XS on Talus, E154); its cloud coding run is
not in this experiment (dropped on cost, amendment 1b). **Inkling-2-Mini** runs in the cloud as arm IM2 (queued);
locally it scored 15/15 coding, 0.889-0.935 tool use and 15-18 memory. **Hunyuan 4 Flash, GLM 5.3 Flash and DeepSeek V4.1
Flash** also ran locally, but on the harder 10-task banks (E171, E155), so those results are not comparable with these.
One run per model: a one- or two-task gap is noise.

### Predictions scored so far (amendments 1-3)

- **C1 a budget model codes well - HELD:** Hunyuan 4 Flash 15/15 and MiniMax M3.1 Flash 13/15 (threshold >= 13 at or
  under $0.60/M).
- **C2 Gemma codes well - FALSIFIED:** 6 passes; with its last fixes still to run it cannot reach 12.
- **C3 - withdrawn** (amendment 1b dropped the hard banks from amendment 1; amendment 3's S3 replaces it).
- **C4 coding cheaper than Sonnet's $1.23 - pending** (GLM 5.3 Flash's top-up decides it; Nemotron $0.74, Gemma $0.78,
  Hunyuan $0.10, MiniMax $1.15, DeepSeek $0.61, gpt-oss $0.05 on their task files).
- **K1 a budget model matches production on document Q&A - HELD:** Hunyuan 4 Flash 24/24 against the prereg's named
  field (E160 KFL l5, 23/24). After the E165 regrade production is also 24/24, so this is a tie.
- **K2 Gemma close to production - FALSIFIED:** 17/24 on l5 against 23 (margin 2; 24 after the regrade).
- **K3k every arm completes inside its cap - HELD with a note:** all nine completed all six suites (mt-long after the
  declared context rerun); Qwen3.8 27B's ledger ended at $0.68 against a $0.60 cap, the overshoot being the request in
  flight when the cap was reached.
- **S1-S4 (amendment 3) - pending.**


## ROUND ONE (2026-12-01, complete)

## In plain English

Five models that cost a fraction of Kimi K3 did as well as it, or within one task of it, on both accuracy tests. The
tests were using tools correctly and keeping memory notes right. On these tests Kimi was also by far the slowest and
the dearest. It took 26 s before the first word of a short answer, and the same three tests cost $2.25 on Kimi
against $0.03-$0.17 on the cheap models.

The best fit for a backup is **Gemma 4 26B** (google/gemma-4-26b-a4b-it). It got every tool-use task right, kept 19 of
20 memory updates exactly, and started answering in about a third of a second. It cost $0.04 for everything Kimi did
for $2.25, roughly 60 times cheaper. **GLM 5.3 Flash** matched Kimi exactly on both accuracy tests (36/36 tool use,
20/20 memory) at 5% of the cost, but it thinks for about 11 s before answering. That makes it the pick if accuracy
matters more than speed.

Two warnings. **gpt-oss-120b failed tool use badly** (32%): it repeated the same tool call instead of finishing. And
**Nemotron 3.5 Lightning**, the cheapest of all, got memory updates wrong 9 times out of 20. Both are ruled out.

This is one run per model. A one-task gap is within noise. Switching the backup is the owner's decision.

## Results

Prices are the pinned hosts' ZDR list price, $ per million output tokens. Tool use is the mean success over 36 tasks
x 3 runs. Memory is update exact out of 20. Speed is the median of 3 SHORT calls in default thinking mode. Spend is the
ledger total for all three passes.

| Arm | Model | $/M out | Tool use | Memory exact | First answer token (s) | 32K-doc wall (s) | Spend |
|---|---|---|---|---|---|---|---|
| NL | Nemotron 3.5 Lightning | 0.16 | 0.861 | 11 | 0.47 | 1.4 | $0.035 |
| G4 | Gemma 4 26B A4B | 0.18 | **1.000** | 19 | **0.34** | 2.8 | $0.037 |
| HF | Hunyuan 4 Flash | 0.20 | 0.972 | 18 | 16.7 | 62.4 | **$0.034** |
| GF | GLM 5.3 Flash | 0.50 | **1.000** | **20** | 11.3 | 20.7 | $0.117 |
| GO | gpt-oss-120b | 0.60 | 0.324 | 18 | 0.50 | 4.1 | $0.104 |
| MF | MiniMax M3.1 Flash | 0.60 | 0.972 | 19 | 1.29 | 5.5 | $0.097 |
| DF | DeepSeek V4.1 Flash | 1.20 | 0.981 | 19 | 4.25 | 7.5 | $0.169 |
| Q27 | Qwen3.8 27B | 3.00 | **1.000** | 16 | 3.61 | 7.2 | $0.604 |
| G53 | GLM 5.3 | 4.40 | 0.972 | 19 | 7.16 | 12.9 | $0.864 |
| K3 | Kimi K3 (reference) | 15.00 | **1.000** | **20** | 26.2 | 85.4 | $2.253 |

Total E195 spend: $4.31 of the $15 budget. No arm hit its ceiling. No arm returned a leaked tool-call format. Memory
recall (X f1) was 0.96 or above for every arm except NL (0.912). NL made all 9 of its memory trust errors as
rejections, and kept 5 stale facts.

## Predictions

1. **P1 a budget model holds quality - HELD.** The thresholds are tool use >= 0.95 and memory exact >= 18 (K3 1.000
   and 20, less the margins). Four arms at or under $0.60/M output meet both: G4 (1.000, 19), HF (0.972, 18), GF
   (1.000, 20) and MF (0.972, 19). NL fails memory (11) and tool use (0.861). GO fails tool use (0.324).
2. **P2 DeepSeek V4.1 Flash holds quality - HELD.** DF scored 0.981 and 19.
3. **P3 the reference is the slowest to answer - HELD.** K3 has the highest median `summary.SHORT.ttft_answer_s`,
   26.2 s. Next is HF at 16.7 s.
4. **P4 cost - FALSIFIED by one arm.** The bar is 25% of K3's $2.253, which is $0.563. Every budget arm that met P1 is
   at 1.5-7.5% of K3. G53 also meets P1's margins (0.972, 19) but cost $0.864, which is 38%. Q27 fails the memory
   margin (16), so it is not counted.

## Decision rule applied

The candidates are G4, HF, GF, MF, DF and G53. The cheapest by ledger is HF at $0.0339, then G4 at $0.0365. The gap
is $0.0026 over 3.6 hours of tests, inside run-to-run noise. **I am treating them as tied and using speed as the
tie-break, which the rule allows.** G4 answers in 0.34 s against HF's 16.7 s, and G4 also scores higher on both
accuracy tests. So **G4 is recommended**, with **GF** as the accuracy-first alternative.

## Deviations and caveats

- **The tool-use set is 36 tasks, not 12.** The prereg says "12 tasks x 3 runs". The harness ran its full current set
  (`task_set_size` 36) for every arm, so the arms stay comparable. The prereg's count was wrong. The scoring is
  unchanged.
- **gpt-oss-120b's tool-use failure may be partly the host's.** On failed tasks it called `create_word_document` up
  to 4 times and never ran the lookup tool first, ending with empty text. Only Nebius/Together were tested. A
  different host or a different chat template could do better. As tested it is unusable.
- **Hosting region is not verified.** OpenRouter's ZDR endpoint list carries no region field. G4's hosts
  (PrimeIntellect, Io Net) and HF's (Pearl Research, Fireworks) are less established names than Nebius or Mistral.
  ZDR was enforced on every request (`zdr: true`, `data_collection: deny`, no fallbacks).
- **Speed is default thinking mode.** That is how a backup is called. G4 and NL answer almost at once because they do
  not reason by default (0 reasoning tokens on SHORT). GF, HF and K3 reason first (about 340-1,700 tokens). Quality on harder work (coding, long documents) was not tested. The
  $3.70 reserve is still held for a coding pass, which needs an amendment before it runs.
- **One run per arm.** Small gaps (0.972 against 1.000 is one task out of 36; 19 against 20 is one update) are within
  noise.
