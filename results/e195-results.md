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

## FINAL (runs complete 2026-12-03 12:59Z; written 2026-12-06)

### In plain English

We set out to find a cheaper cloud backup than Kimi K3 and, on the owner's request, widened it into a survey of what
current open-weights models can do, rented from hosts that keep no data. Twenty-nine models ran on some or all of the
same tests our local models take. Total spend across all ledgers $50.80 over 1-3 Dec (budget raised by the owner during the run, amendments 3h-3i).

**The best cheap rented open models now match our production local model** (Qwen3.8 Flash-Next on Halogen) on
everyday knowledge work and everyday coding. Ten solved all 15 everyday coding fixes. On the 10 large coding changes
**Hunyuan 4 Flash solved 10 of 10 for $0.23**, level with GPT-6.1 Sol and the Claude models; the next best rented
open model, DeepSeek V4.1 Flash, solved 6 of the 8 it reached; production on our box solves 5. **The frontier still leads
on client drafting**: GPT-6.1 Sol beat every open model judged blind (E197).

**The best all-round cheap pick is MiMo V2.6 Flash** ($0.28 per million output tokens): first word in 0.9 s, 24/24
and 12/12 on document questions, 7/7 writing, 15/15 coding fixes, 5/10 large changes, $0.82 for everything.
**Hunyuan 4 Flash is the strongest coder** but waits 17 s before its first word.

Two kinds of score in the table are not about the model and must not be read as model failures:
1. **"cut off"** items hit OUR answer or time limit (a harness cut; HARNESS-RULES Rule 17). They are unscored, not wrong.
2. **Four arms ran with the host's thinking OFF** because no reasoning setting was sent (F211): Gemma 4 26B, DeepSeek
   V4 Flash, DeepSeek V4 Pro and Nemotron 3.5 Lightning. With thinking on, Gemma matches our box (E196 amendment 2).
   Their rows here understate them.

### Final table (results/e195/score_all.py --md, 2026-12-06)

"-" = not run. Hard /10 = the E167 bank; partial runs: DeepSeek V4.1 Flash 6 of 8 run, GLM 5.3 Flash 3 of 4,
Inkling-2-Small 3 of 4 (budget caps). One run per model: a one- or two-task gap is noise.

| Model | $/M out | Answer s | Tool use | Memory /20 | l5 | pr1 | writing | mt-l4 | mt-long | h6-date | Coding /15 | Hard /10 | Spend $ |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Nemotron 3.5 Lightning | 0.16 | 0.5 | 0.86 | 11 | 6/24 | 10/12 | 1/7 | 2/16 | 0/29 | 0/6 | 7/15 | - | 0.86 |
| Gemma 4 26B | 0.18 | 0.3 | 1.00 | 19 | 17/24 | 12/12 | 7/7 | 5/16 | 17/29 | 5/6 | 6/15 | - | 1.18 |
| Hunyuan 4 Flash | 0.20 | 16.7 | 0.97 | 18 | 24/24 | 11/12 | 4/7 (3 cut off) | 10/16 | 20/29 | 6/6 | 15/15 | 10/10 | 0.42 |
| GLM 5.3 Flash | 0.50 | 11.3 | 1.00 | 20 | 24/24 | 12/12 | 4/7 (3 cut off) | 11/16 | 20/29 | 5/6 | 15/15 | 3/10 | 3.65 |
| gpt-oss-120b | 0.60 | 0.5 | 0.32 | 18 | 23/24 | 10/12 | 3/7 | 9/16 | 19/29 | 5/6 | 0/15 | - | 0.24 |
| MiniMax M3.1 Flash | 0.60 | 1.3 | 0.97 | 19 | 24/24 | 11/12 | 7/7 | 10/16 | 19/29 | 5/6 | 13/15 | - | 1.37 |
| DeepSeek V4.1 Flash | 1.20 | 4.2 | 0.98 | 19 | 23/24 | 9/12 | 6/7 | 11/16 | 20/29 | 6/6 | 15/15 | 6/10 | 1.88 |
| Qwen3.8 27B | 3.00 | 3.6 | 1.00 | 16 | 24/24 | 12/12 | 7/7 | 10/16 | 19/29 | 5/6 | 15/15 | - | 4.14 |
| GLM 5.3 | 4.40 | 7.2 | 0.97 | 19 | 24/24 | 12/12 | 6/7 (1 cut off) | 11/16 | 19/29 | 5/6 | - | - | 1.84 |
| Kimi K3 (reference) | 15.00 | 26.2 | 1.00 | 20 | - | - | - | - | - | - | - | - | 2.25 |
| gpt-oss-20b | 0.09 | 3.2 | 0.99 | 17 | 23/24 | 11/12 | 1/7 (1 cut off) | 7/16 (1 cut off) | 17/29 | 5/6 | 7/15 | - | 0.38 |
| Qwen3.5 9B | 0.12 | 68.4 | 1.00 | 14 | 12/24 (11 cut off) | 4/12 (7 cut off) | 6/7 (1 cut off) | - | - | 5/6 | 4/15 | - | 0.36 |
| Inkling-2-Mini | 0.15 | 4.0 | 0.85 | 18 | 22/24 | 8/12 (4 cut off) | 2/7 (5 cut off) | 10/16 | 19/29 (1 cut off) | 5/6 | 15/15 | 4/10 | 1.17 |
| DeepSeek V4 Flash | 0.14 | 0.6 | 0.99 | 17 | 15/24 | 12/12 | 4/7 | 8/16 | 16/29 | 5/6 | 13/15 | - | 0.32 |
| Ling 3.0 Flash | 0.18 | 1.4 | 1.00 | 19 | 22/24 | 11/12 | 6/7 | 10/16 | 17/29 | 3/6 | 12/15 | - | 0.23 |
| Nemotron 3 Nano 30B | 0.24 | 0.8 | 0.97 | 5 | 22/24 | 11/12 | 2/7 (5 cut off) | 10/16 | 19/29 (1 cut off) | 4/6 | 3/15 | - | 0.33 |
| Inkling-2-Small | 0.25 | 7.7 | 0.94 | 19 | 24/24 | 12/12 | 7/7 | 11/16 | 20/29 | 6/6 | 15/15 | 3/10 | 1.84 |
| MiMo V2.6 Flash | 0.28 | 0.9 | 0.99 | 18 | 24/24 | 12/12 | 7/7 | 10/16 | 19/29 | 5/6 | 15/15 | 5/10 | 0.82 |
| Nemotron 3 Super 120B | 0.32 | 0.8 | 0.96 | 17 | 24/24 | 11/12 | 3/7 (3 cut off) | 10/16 | 19/29 | 4/6 | 10/15 | - | 0.74 |
| Qwen3.6 35B | 0.40 | 44.6 | 1.00 | 19 | 24/24 | 11/12 | 5/7 | - | - | 0/6 | 9/15 (1 cap-stopped) | - | 1.71 |
| Qwen3.8 Flash | 0.50 | - | 0.95 | - | 18/24 | 12/12 | 5/7 | - | - | 0/6 | - | - | 0.76 |
| MiMo V2.6 Pro | 0.78 | 0.8 | 0.97 | - | 24/24 | 12/12 | 7/7 | 11/16 | 20/29 | 6/6 | 14/15 | - | 1.07 |
| MiniMax M3 | 0.88 | 12.0 | 0.31 | - | 24/24 | 10/12 | 3/7 (3 cut off) | 3/16 | 1/29 | 5/6 | 14/15 | - | 2.43 |
| DeepSeek V4 Pro | 2.08 | 0.8 | 1.00 | - | 16/24 | 12/12 | 3/7 | 9/16 | 17/29 | 6/6 | 14/15 | - | 2.87 |
| Qwen3.5 397B | 3.00 | - | 0.98 | - | 22/24 | 5/12 (1 cut off) | 0/7 | - | - | 0/6 | 15/15 | - | 4.13 |
| Mistral Large 4 | 2.10 | 8.8 | 1.00 | - | 23/24 | 11/12 | 7/7 | 10/16 | 18/29 | 5/6 | 7/15 | - | 1.65 |
| Hunyuan 4 | 2.50 | - | - | - | - | - | - | - | - | - | 15/15 | - | 4.12 |
| Nemotron 3 Ultra | 2.15 | - | - | - | - | - | - | - | - | - | 14/15 | - | 2.49 |
| Amazon Ergo | 3.00 | - | - | - | - | - | - | - | - | - | 15/15 | - | 2.56 |
Spend in the rows above: $47.80. Total E195 spend, all ledgers (includes pair-only arms): $50.80

### Same model rented and on our box (F210)

Identical for Inkling-2-Mini (15/15 both) and Qwen3.8 27B (15/15 both). Qwen3-Coder 30B and Qwen3-Coder-Next lose
about a third rented (11 and 12 on our box, 4 and 5 rented, 8 and 8 rented with our settings). Production's own model
rented could not be run on coding: its only no-retention host rate-limited every run (host capacity, not a result).

### Predictions, final

- **C1** a budget model codes well: HELD (Hunyuan 4 Flash 15/15, MiniMax M3.1 Flash 13/15).
- **C2** Gemma codes well: FALSIFIED (6/15, thinking off; F211).
- **C3** withdrawn (amendment 1b).
- **C4** every arm's E154 coding spend under Sonnet's $1.23: FALSIFIED. GLM 5.3 Flash $2.29 (it uses many turns per
  fix); every other arm of the seven was under (Hunyuan 4 Flash $0.10, gpt-oss-120b $0.05, DeepSeek V4.1 Flash $0.61,
  Nemotron 3.5 Lightning $0.74, Gemma 4 $0.97, MiniMax M3.1 Flash $1.19).
- **K1** HELD, **K2** FALSIFIED, **K3k** HELD with a note (scored in the interim section below).
- **S1** a cheap new arm reaches tool use >= 0.95 and memory >= 18: HELD (MiMo V2.6 Flash 0.99 / 18; Ling 3.0 Flash
  1.00 / 19).
- **S2** a new arm at or under $0.50/M passes >= 14/15: HELD (Inkling-2-Mini, Inkling-2-Small, MiMo V2.6 Flash, 15/15).
- **S3** no arm matches GPT-6.1 Sol's 10/10 on the large changes: FALSIFIED (Hunyuan 4 Flash 10/10).
- **S4** cloud Inkling-2-Mini within 2 of local memory 18 and within 0.05 of local tool use 0.889: HELD (18; 0.85).

### Decision

No change to production. The cloud backup recommendation moves from Kimi K3 to the owner's choice between MiMo V2.6
Flash (all-round, fast, cheap) and Hunyuan 4 Flash (best coding, slow start); both are zero-data-retention routes.
Client-facing drafting stays with a frontier model.

## INTERIM NOTES, 2026-12-02 (superseded by FINAL above where they differ; kept as the record)

### Latest (2026-12-02 ~17:00Z, runs continue)

- **Large coding changes (the E167 bank, 10 tasks):** Hunyuan 4 Flash **10/10 for $0.23**, the same score as
  GPT-6.1 Sol (10/10, $1.95), Claude Sonnet, Opus and Fable (10/10, E178). Production on our box scores 5/10.
  Inkling-2-Mini 4/10. Inkling-2-Small 3 of 4 run (cap reached; 6 not run). MiMo V2.6 Flash, GLM 5.3 Flash and
  DeepSeek V4.1 Flash are running (amendment 3g). Prediction S3 (no arm matches Sol's 10/10) is FALSIFIED.
- **Client drafting, judged blind against GPT-6.1 Sol (E197):** Sol wins clearly against every open model judged
  so far. DeepSeek V4 Pro lost 10 of 10 with both judges. DeepSeek V4.1 Flash and MiMo V2.6 Flash lost 8 of 10 with
  Grok 4.7 (Kimi K3.1 Pro's retries are pending). Hunyuan 4 Flash and GLM 5.3 Flash are being judged.
- **Same model, our box against rented (F210):** identical for Inkling-2-Mini and Qwen3.8 27B (15 and 15); the
  Qwen3-Coder models lose a third rented (11-12 on our box, 4-5 rented, 8 with our settings).
- **Production's own model rented:** its only ZDR host (Featherless) rate-limited every coding run, so that pair is
  NOT RUN (host capacity); its speed, memory, tool-use and knowledge-work tests completed.
- **So, where the frontier still leads:** writing client-ready work, not coding.

### In plain English

We set out to find a cheaper cloud backup than Kimi K3, then widened the test to "what can open-weights models do now"
on the owner's request (budget raised to EUR 30). So far eleven models are fully through speed, tool use and memory, ten
through the knowledge-work suites and seven through the 15 everyday coding fixes. Seventeen more are under way.

**Two models stand out.** **Hunyuan 4 Flash** ($0.20 per million output tokens) solved all 15 coding fixes for $0.10 in
total, scored 24 of 24 on hard document questions and 20 of 29 on a long conversation, level with our production
local model on both. Its weakness is speed: 17 seconds before the first word. **DeepSeek V4.1 Flash** ($1.20)
also solved all 15 fixes ($0.61) and is far quicker (4 seconds). **MiniMax M3.1 Flash** solved 13 of 15 and is quick (1.3 s).

> **Correction 2026-12-04 (F211, E196 amendments 2-3):** four arms here ran with the cloud host's thinking OFF (no reasoning parameter was sent): Gemma 4 26B, DeepSeek V4 Flash, DeepSeek V4 Pro and Nemotron 3.5 Lightning. With thinking on, their l5 scores are 23, 24, 23 and 24 of 24 (were 17, 15, 16 and 6). Their other suites and coding rows here are thinking-off measurements and are not verdicts on the models. See results/e196-results.md.

> **Correction 2026-12-04 (E196 amendment 2):** Gemma 4's cloud rows here ran with the host's thinking OFF. With thinking on, the same host scores l5 23/24 and pr1 10/12, the same as our box. The "does not hold up" reading below is withdrawn for documents; coding with thinking is untested. See results/e196-results.md.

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

### Does model size decide it? Provisional lines (2026-12-02, will be redrawn when the survey finishes)

Sizes are from the published weight files (Hugging Face safetensors total) and the model cards' own "active
parameters" statements, fetched 2026-12-02 (results/e195/model_sizes.json). "Active" is what the model uses per word:
a mixture-of-experts model stores many experts but runs only a few. Scores are E195 (cloud) or the named local
experiment on the same instrument. "-" = not measured.

| Model | Where | Total | Active | Coding (15) | Tool use | Memory (20) | Docs l5 (24) | Long conv. (29) |
|---|---|---|---|---|---|---|---|---|
| Qwen3.5 9B | cloud | 9.7B | 9.7B (dense) | **4** | - | - | - | - |
| gpt-oss-20b | cloud | 21B | 3.6B | **7** | 0.99 | 17 | 23 | 17 |
| Gemma 4 26B A4B | cloud | 26B | 4B | **6** (3 not run) | 1.00 | 19 | 17 | 17 |
| Inkling-2-Mini | local (CIRU, E186) | 26.4B | 3.4B | **15** | 0.89 | 15 | - | - |
| Tess-4.5 26B | local (CIRU, E186) | 26.4B | 3.4B | **14** | 0.96 | 17 | - | - |
| Qwen3.8 27B | local (Talus, E154) | 27.8B | 27.8B (dense) | **15** | - | - | - | - |
| Qwen3-Coder 30B | local (E154) | 30.5B | 3.3B | **11** | - | - | - | - |
| Nemotron 3.5 Lightning | cloud | 31.6B | 3B | **7** | 0.86 | 11 | 6 | 0 |
| Qwen3-Coder-Next | local (E154) | 80B | 3B | **12** | - | - | - | - |
| gpt-oss-120b | cloud | 117B | 5.1B | **0** | 0.32 | 18 | 23 | 19 |
| Laguna-S-2.1 | local (Talus, E154) | 118B | 8B | **13** | - | - | - | - |
| Ling-3.2-air | local (E176) | 124B | 5.5B | **1** | - | - | - | - |
| Qwen3.8 Flash-Next (production) | local (Halogen) | 180B | 6B | **15** | 1.00 | 19 | 24 | 20 |
| Hunyuan 4 Flash | cloud | 220B | 12B | **15** | 0.97 | 18 | 24 | 20 |
| MiniMax M3.1 Flash | cloud | 220B | not verified (card copies M3's) | **13** | 0.97 | 19 | 24 | 19 |
| GLM 5.3 Flash | cloud | 321B | 18B | 4 of 4 run | 1.00 | 20 | 24 | 20 |
| DeepSeek V4.1 Flash | cloud | 763B | not stated | **15** | 0.98 | 19 | 23 | 20 |
| GLM 5.3 | cloud | 753B | not stated | - | 0.97 | 19 | 24 | 19 |
| Kimi K3 | cloud | 2.8T | not stated | - | 1.00 | 20 | - | - |

**The lines, as far as the evidence goes today:**

1. **Under about 20B total, no.** The two models below that line (Qwen3.5 9B: 4/15; gpt-oss-20b: 7/15) fail most
   coding fixes, and Qwen3.5 9B also takes over a minute to answer anything. They are fine for single-step tool use.
2. **25-35B is the borderline: it depends on the model, not the size.** At almost the same size (26-32B, 3-4B active)
   coding scores run from 6-7 (Gemma 4, Nemotron Lightning) to 14-15 (Inkling-2-Mini, Tess-4.5, Qwen3.8 27B). A good
   model of this size can do our everyday coding; a poor one cannot, and only a test tells them apart. This is the
   class that fits easily on this box.
3. **From about 100B total and 6B active up, most models do everything we measure,** apart from large coding changes:
   13-15/15 coding, 23-24/24 documents, 19-20/29 conversation. The exceptions, gpt-oss-120b (tool-call format) and
   Ling-3.2-air (repeats itself), fail for a specific defect, not for size. Size is necessary, not sufficient.
4. **Active parameters alone do not predict it.** Production uses 6B per word and scores like models using 12-18B;
   Qwen3-Coder-Next uses 3B and scores 12. Total size, training and the model's generation matter as much.
5. **Easy tasks need little.** Office tool use and short document questions are passed by nearly everything above
   20B. Size matters for multi-step work: coding fixes, long conversations, keeping memory exact.
6. **Unknown: large coding changes.** No open-weights model has scored above 5/10 on the 10 large changes yet
   (production, locally); the frontier scores 10/10. The cloud open-weights runs on that bank are queued, so this line
   is not drawn yet.

Caveats: one run per model; local and cloud runs differ in quantisation (local Q4-Q8, cloud FP8/FP4/BF16) and engine;
the 25-35B class has more local than cloud data. These lines are a working summary, not a law.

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

### True cloud-vs-local pairs (the same model in both places): the key comparison

A true pair is the same model on the same test, once on this box and once in the cloud. It is the only fair answer
to "what do we lose, or gain, by running locally?": quantisation (local Q3-Q8 against cloud FP8/BF16), engine and
settings. Comparing different models of similar size does not answer it. Status at this update (amendment 3c adds the
missing runs):

| Model | Test | Local | Cloud | Status |
|---|---|---|---|---|
| Qwen3.8 Flash-Next (production's model) | all suites, 15 fixes, 10 large changes | 1.00 tool use, 19 memory, 24/24 docs, 20/29 conv., 15/15, 5/10 | arm Q38F | queued |
| Inkling-2-Mini | tool use, memory, 15 fixes | 0.889 (CIRU v1.6.0), 15 memory, 15/15 | 0.85 tool use, 22/24 docs; memory and fixes pending | in progress |
| Qwen3.8 27B | 15 fixes | 15/15 (IQ4_XS, Talus) | arm Q27 | added (3c) |
| Qwen3-Coder 30B A3B | 15 fixes | 11/15 (Q4_K_M) | arm QC30 | added (3c) |
| Qwen3-Coder-Next | 15 fixes | 12/15 (Q4_K_M) | arm QCN | added (3c) |
| Ling-3.2-air | 15 fixes | 1/15 (Q3_K_M, time-limited, repeated itself) | arm L32 | added (3c) |
| Hy4-Flash | 10 large changes | 3/10 (every task ran its full hour) | arm HF on E167 | queued |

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

## Audit note (2026-12-07): coding scores cut by a token limit

A sweep of every saved record (owner 7 Dec: "Audit all, rerun the affected") found coding tasks in this survey that
failed after a reply was cut by a token limit (`length_stops` >= 1 or `stop_reason` "length-cut"), not ended by the
model. Those failures measured the limit. Owner 7 Dec, on rerunning them: "Don't rerun; mark them", and "I don't want
to spend any more money on Cloud runs for verification." So these scores stand as floors, marked here and in the next
release:

| Arm | Bank | Passed | Failed after a cut |
|---|---|---|---|
| L32 | everyday fixes (/15) | 0 | 10 |
| NN | everyday fixes (/15) | 3 | 5 |
| NS | everyday fixes (/15) | 10 | 2 |
| NL | everyday fixes (/15) | 7 | 2 |
| G4 | everyday fixes (/15) | 6 | 1 |
| IM2 | hard changes (/10) | 4 | 6 |
| MMF | hard changes (/10) | 5 | 5 |

Source: results/e195/coding/e154/<arm>/ and results/e195/coding/e167/<arm>/ task records.
