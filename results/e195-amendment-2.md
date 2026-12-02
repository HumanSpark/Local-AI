<!--
# File: results/e195-amendment-2.md
# Purpose: E195 amendment 2 - the light knowledge-work set on all nine non-reference arms, declared before it runs.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Owner 2026-12-01: "Then knowledge work", then chose "Light set on all 9" over the full set ($16 est.). The
# prereg and amendment 1 are not edited. Runner results/e195/kw.sh, through tools/cloud_proxy.py on 127.0.0.1:8196
# (pinned ZDR hosts, no fallbacks, per-arm ceiling). Runs alongside the coding pass (which calls OpenRouter directly).
# One unscored smoke ran first: NL on pr1, 10/12, $<0.01 (scratchpad only, not banked).
-->

# E195 AMENDMENT 2 - light knowledge-work set

## In plain English

These are the same judge-free suites production was accepted on in E160: answering from documents, judging what to
refuse, writing to a brief, long conversations and date arithmetic with a tool. Tool use was already measured in E195.
The 4.1M-token real-documents suite (kw-eval) is left out on cost, by the owner's choice. There is no Kimi row; the
comparison point is production Flash-Next's E160 scores (KFL).

## Suites (E160 runners, unchanged; default thinking; --max-tokens 32768, --ctx 131072, --external on the proxy)

| suite | items | runner |
|---|---|---|
| l5 (hard document Q&A) | 24 | run_ps_eval.py --tier l5 |
| pr1 (refuse / comply) | 12 | run_ps_eval.py --tier pr1 |
| writing | 7 | run_writing_eval.py (built-in checks; no AI judge) |
| mt-l4, mt-long | graded turns | run_multiturn_eval.py --conversation l4 / long |
| h6-date (tools on) | 6 | run_h6_date_arm.py --tier l4-date --tools on |

Order: cheapest arm first (NL G4 HF GF GO MF DF Q27 G53). Ceilings: NL $0.10, G4 $0.10, HF $0.15, GF $0.25, GO
$0.20, MF $0.25, DF $0.40, Q27 $0.60, G53 $0.90, $2.95 in total. With E195 ($4.31) and coding (amendment 1b, $7.70
max), the worst case is $14.96. A ceiling hit (HTTP 402) stops that suite, and it is reported incomplete, never as a
miss. Data: the suite items are the same ones run locally since E67/E160. Sending them over ZDR was approved ("If zdr,
it's ok").

## Predictions (each names its field)

1. **K1:** at least one arm priced at or under $0.60/M output scores >= production KFL's E160 l5 correct count
   (results/e160/raw/KFL/l5.json).
2. **K2:** G4 scores within 2 of KFL on l5 correct and within 1 on pr1 correct.
3. **K3k:** every arm completes all six suites inside its ceiling.

## Reporting

Per arm and suite: the runner's own headline score, from each `results/e195/kw/<arm>/<suite>.json`, beside KFL's.
One run each; small gaps are noise.

## Deviation (21:08Z, during NL): mt-long context

mt-long's longest prompt is 104,322 tokens, plus max_tokens 33,280, which needs 137,602 against the declared --ctx
131,072. The runner's preflight refused it before sending anything, so $0 was spent. E160 ran at --ctx 262144. When
the first pass ends, mt-long is rerun for every arm with --ctx 262144 (proxy and runner). Nothing else changes. An arm
whose host context is smaller fails at the provider, and is reported as unable to run mt-long, never as a score.
