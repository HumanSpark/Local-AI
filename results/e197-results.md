<!--
# File: results/e197-results.md
# Purpose: E197 results - five open-weights models against GPT-6.1 Sol on E162's client drafting, judged blind, like for like.
# Project: sparkbench | Date: 2026-12-02
#
# Overview: Scored against results/e197-prereg.md (D1-D3, amendment 1). Drafts results/e197/drafting/drafts-*.json
# (G and L reused from E162), checks grade.json (CHECKER 2026-11-17.1 on every draft), verdicts judge-grok-4.7.json and
# judge-kimi-k3.1-pro.json. Each record's `outcome` names the winning slot (x or y) once both orders agree.
-->

# E197 RESULTS - on client drafting, GPT-6.1 Sol still clearly beats the best open models

> **Correction 2026-12-04 (F211):** DeepSeek V4 Pro's 10 drafts were generated with thinking OFF (0 of 10 calls had reasoning tokens; the other four open models reasoned on 10 of 10). Its "lost 10 of 10" result measures the thinking-off configuration only. A thinking-on rerun is queued.

## In plain English

Five of the best open models from the cloud survey wrote the same ten client-style documents GPT-6.1 Sol wrote in
November. Two AI judges from other companies compared each one with Sol's draft without knowing which was which. Sol
won almost every comparison, against every open model, under both judges. The closest open models (GLM 5.3 Flash and
Hunyuan 4 Flash) still lost by 5 to 9 out of 10. That is about the same margin Sol had over our own local model in
November (7 to 9).

So the open models that now match the frontier on coding do not match it on writing client-ready documents. This is
where paying for a frontier model still pays.

## Results (net = open-model wins minus Sol wins, out of 10 jobs; an incomplete draft counts as a loss)

| Open model | Grok 4.7: Sol / tie / open / other | Kimi K3.1 Pro: Sol / tie / open | Net (Grok, Kimi) | Mechanical flags (dropped negatives, fabrication candidates) | Median time per draft |
|---|---|---|---|---|---|
| DeepSeek V4 Pro (flagship) | 10 / 0 / 0 | 10 / 0 / 0 | -10, -10 | 1, 2 | 6 s |
| DeepSeek V4.1 Flash | 8 / 1 / 0, 1 unparsed | 9 / 1 / 0 | -8, -9 | 0, 0 | 35 s |
| MiMo V2.6 Flash | 8 / 1 / 1 | 9 / 1 / 0 | -7, -9 | 0, 0 | 17 s |
| Hunyuan 4 Flash | 7 / 2 / 1 (1 incomplete) | 9 / 1 / 0 (1 incomplete) | -6, -9 | 3, 1 | 131 s |
| GLM 5.3 Flash | 8 / 1 / 0, 1 unparsed (2 incomplete) | 7 / 1 / 2 (2 incomplete) | -8, -5 | 5, 2 | 114 s |
| GPT-6.1 Sol (E162 drafts, reused) | - | - | - | 0, 0 | 9 s |
| Production on our box (E162 L, reference) | lost to Sol by 7 | lost to Sol by 8 | - | 0 (2 trap hits) | 18 s |

"Incomplete" = the draft hit the 16,000-token cap that Sol's arm also had (pre-registered: not re-asked, scored as a
loss). Kimi's empty replies were re-asked once (the E162 rule). The tallies include the retries.

## Predictions

1. **D1 no open model beats Sol under both judges - HELD.** None did; the best single result is one win.
2. **D2 at least one open model within 3 net of Sol under both judges - FALSIFIED.** The closest are -5 (GLM 5.3 Flash,
   Kimi) and -6 (Hunyuan 4 Flash, Grok).
3. **D3 the open models' mechanical flags are no worse than Sol's - FALSIFIED for three arms.** Sol has zero flags.
   DeepSeek V4.1 Flash and MiMo V2.6 Flash also have zero, but GLM 5.3 Flash (7), Hunyuan 4 Flash (4) and DeepSeek V4
   Pro (3) dropped negatives from the brief or added unsupported specifics.

## Like for like, as declared

The same ten tasks, prompt, temperature 0, 16,000-token cap, judges, rubric and checker as E162; Sol's drafts are from
15 Nov, the open drafts from 2 Dec. Open models reached their ZDR hosts through tools/cloud_proxy.py, as in E195.

## What it means

Together with E195: open models now match the frontier on everyday knowledge-work suites, everyday coding and (for
Hunyuan 4 Flash) large coding changes, but not on client-ready drafting, where the gap is accuracy (dropped
conditions, added specifics) as in E162. For the report: keep a frontier model for anything that goes to a client.

## Amendment 2: GPT-6.2 Astra (arm A) - scored 2026-12-03

**In plain English:** OpenAI's bigger model, GPT-6.2 Astra, beat every open model on client drafting, under both
judges. But it did not clearly beat GPT-6.1 Sol: one judge gave Astra a narrow win, and the other preferred Sol. Its
margins over the open models were mostly smaller than Sol's. It also made one accuracy slip that Sol did not: it
dropped one of the brief's restrictions. Astra costs 4 times as much per token as Sol, so on this evidence it does
not justify that price for client drafting.

Net = Astra wins minus the other model's wins, out of 10 jobs. Following the amendment 1 rule, an incomplete draft
from the other model counts as a win for Astra; this affects HF (C09) and GF (C03, C06), whose pairs were skipped
with `--skip-missing`. Kimi gave no usable verdict on two Astra-vs-Sol jobs (C02 and C09), even after the empty-reply
re-ask, so those are left out of the count.

| Astra against | Grok 4.7: Astra / tie / other | Kimi K3.1 Pro: Astra / tie / other | Astra net (Grok, Kimi) | Sol's net over the same model (Grok, Kimi) |
|---|---|---|---|---|
| GPT-6.1 Sol | 5 / 1 / 4 | 2 / 1 / 5, 2 unparsed | +1, -3 | - |
| Hunyuan 4 Flash | 5 / 2 / 3 (1 incomplete) | 7 / 2 / 1 (1 incomplete) | +2, +6 | +6, +9 |
| DeepSeek V4.1 Flash | 6 / 3 / 1 | 7 / 1 / 2 | +5, +5 | +8, +9 |
| MiMo V2.6 Flash | 7 / 2 / 1 | 9 / 1 / 0 | +6, +9 | +7, +9 |
| GLM 5.3 Flash | 9 / 0 / 1 (2 incomplete) | 5 / 1 / 4 (2 incomplete) | +8, +1 | +8, +5 |
| DeepSeek V4 Pro | 9 / 1 / 0 | 9 / 1 / 0 | +9, +9 | +10, +10 |

Mechanical checks (grade.json, CHECKER 2026-11-17.1): Astra had 1 dropped negative (C08, the exclusivity clause:
"cannot use another provider during the term"), 0 trap hits and 1 fabrication candidate (C05, "58000"). Sol had 0, 0
and 0. Astra's median time per draft was 9.0 s against Sol's 8.8 s. Its drafts were shorter: 2,016 words in total
against Sol's 2,286, and 2,843 completion tokens against 4,253.

### Predictions

1. **A1 Astra beats Sol under both judges - FALSIFIED.** Grok gave +1 and Kimi gave -3.
2. **A2 Astra beats every open model under both judges, each by at least Sol's margin - FALSIFIED.** Astra won all
   ten pairings, so the first half holds. Its margin only matched Sol's in 2 of 10 (MiMo under Kimi, +9 each; GLM
   under Grok, +8 each) and never beat it. It fell short in the other 8, by the most against Hunyuan 4 Flash under Grok (+2
   against +6) and GLM 5.3 Flash under Kimi (+1 against +5).
3. **A3 Astra's mechanical flags are no worse than Sol's - FALSIFIED.** Astra had 1 trap hit plus fabrication
   candidate, and Sol had 0. Astra also dropped one negative, and Sol dropped none.

**What it means:** for client drafting, the bigger and pricier frontier model does not beat Sol. One run per model,
so a gap of one or two jobs is noise. Sol remains the frontier reference for this task.
