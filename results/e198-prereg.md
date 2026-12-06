<!--
# File: results/e198-prereg.md
# Purpose: Pre-registration for E198 - Qwen4-35B-A3B on this box (two quantisations) and, when a no-retention cloud host lists it, its cloud partner.
# Project: sparkbench | Date: 2026-12-04
#
# Overview: Owner 2026-12-04: "change of priorities potentially ... Allowing $15 for cloud to local comparison, plus
# find good versions to test." Runner tools/run_e154_arms.sh arms Q48 Q44 via results/e198/window.sh (bench window:
# chat down). Engine: upstream llama.cpp 59b716523 (2026-12-03, first build containing "model: qwen4" #33626), Vulkan.
# Raw: results/e198/raw/<arm>/. Written before any E198 run.
-->

# E198 PRE-REGISTRATION - Qwen4-35B-A3B, our box and the cloud

## In plain English

Qwen released Qwen4-35B-A3B on 3 Dec 2026 (Apache-2.0): 35 billion parameters with 3 billion active per token, image
input, a 1M-token context. Converted files and llama.cpp support landed within a day. We test whether it does our
everyday coding fixes and document questions on this box, whether a smaller file loses anything, and, once a cloud
host that keeps no data lists it, whether the rented copy scores the same. Nothing here has been run yet.

## Arms

| Arm | What | Source, pinned |
|---|---|---|
| Q48 | Q8_0, 59,402,710,432 B (about 37.6 GB resident; the n-gram embedding table stays on disk) | ggml-org/Qwen4-35B-A3B-GGUF @ 1397301, oid 346e6363...23b0 |
| Q44 | Q4_K_M, 36,007,915,136 B (about 21.9 GB resident), imatrix | same repo, oid 064e8f1c...7dea |
| Q4C | cloud copy on a zero-data-retention OpenRouter host, pinned host, no fallbacks | NOT LISTED on OpenRouter at 02:19Z 4 Dec (only qwen/qwen4-max); arm opens when it is |

The MTP head (mtp-...-Q8_0.gguf, oid 2e991bee...4f9c) is downloaded but NOT used in these arms: speculative decoding
changes speed only and would add a second variable. Both local files are under the 60 GiB load line.

Engine: `llama-server -c 163840 -fa on -ngl 999 --jinja`, slots auto, `--lazy-mode` left at its default (auto).
Sampling from the model card, thinking mode: temperature 1.0, top_p 0.95, top_k 20; reasoning effort left at the
model's default (high). Same runners, banks and timeouts as E196: speed (tools/e195_speed.py), E154 coding (15 fixes,
`--isolate podman`, 1200 s per task), then suites l5, pr1 and tool use. One run each.

**Order:** Q48 first (the better file answers "is the model good"), then Q44. Harder banks (E156, E167) only if Q48
passes 14 or 15 of E154 (coding ladder, easiest first).

**Cloud budget:** USD 15.00 hard, own ledger folder results/e198/ledger/, guard at 14.00, separate from E195's cap.
Q4C runs the same E154 bank and suites as the local arms with the host's defaults plus the card's sampling.

## Predictions (field named for each)

1. **Q1:** Q48 E154 `passed` >= 13 of 15. (Qwen3.8 27B and Inkling-2-Mini score 15 locally; Qwen3.6 35B scored 9 in
   the cloud with one cap-stopped.)
2. **Q2:** Q44 E154 `passed` is within 2 of Q48's.
3. **Q3:** Q48 l5 correct count >= 22 of 24.
4. **Q4 (when Q4C exists):** Q4C E154 `passed` is within 2 of Q48's. A larger gap either way is a finding about the
   host or the quantisation, named as such.
5. **Q5:** Q48 mean wall time per E154 task (harness `wall` field, passed and failed tasks) is under 600 s.

## Decision rule

If Q48 scores 15 of 15 on E154 and >= 23 on l5, it goes up the coding ladder and becomes a candidate against the
production model; a production change needs the harder banks and is the owner's decision. If Q48 scores under 13, it is
recorded and parked. Either way the result is one run on our tasks.

## Declared risks

New architecture on a build one day old: a load failure, template fault or crash is a finding, not a reason to
patch around it. benchhost had two thermal power-offs this week under load steps; runs go ahead per the owner's
policy and a power-off is diagnosed, with the last thermal lines recorded.

## Amendment 1 (2026-12-04 09:27Z, after Q48 E154 and suites, before any Q44 or E156 run)

Q48 scored E154 15/15, l5 24/24, pr1 12/12, tool use 1.00 (window 06:50-08:21Z). By the decision rule it goes up the
coding ladder. Added, in this order:
1. Window 2, 09:50-13:20Z: Q44 (Q4_K_M), same passes as Q48 (speed, E154, l5, pr1, tool use). Tests Q2.
2. Window 3, 14:00-16:20Z: Q48 on the frozen E156 bank (10 larger changes, results/e156/bank.jsonl), coding only,
   60-minute budget per task as in E156, raw in results/e198/raw-e156/. Clears meetingmind 13:30 and 16:30Z.
   **Q6:** Q48 E156 `passed` >= 5 of 10 (the production model on this box solved 5; the blog draft's figure).
   Unfinished tasks at 16:20Z resume in a later window.
E167 (hard bank) only if Q48 passes >= 8 of 10 on E156. Owner assumed in the building (Friday daytime).

## Amendment 2 (2026-12-04 09:37Z, before any low-effort run): high against low thinking

Owner, 4 Dec: "Make sure to document and test hi v lo thinking." Arm **Q48L** = the Q8_0 file and server exactly as
Q48, with `reasoning_effort: "low"` on every request (coding sampling, l5, pr1 and tool use). Q48 ran at the model's
default effort, which the model's own chat template resolves to **high** (template text: "reasoning_effort if
reasoning_effort is not none else 'high'"; supported levels xhigh, high, low, off). llama-server 59b716523 passes the
request's top-level `reasoning_effort` into the template (tools/server/server-common.cpp, "Parse the OAI
reasoning_effort field"). No separate speed probe for Q48L: per-task wall time and turns from the coding records are
the speed comparison.

Window 2 now runs Q48L first, then Q44 (09:50-13:20Z; whatever is unfinished resumes later).

**Q7:** Q48L E154 `passed` >= 13 of 15 (within 2 of Q48's 15).
**Q8:** Q48L mean E154 `wall` is at least 25% below Q48's (Q48: 208 s mean over 15 tasks).
**Q9:** Q48L l5 correct >= 22 of 24.
Effect check: if Q48L's coding transcripts show the same reasoning length as Q48's, the setting did not reach the
model; that is reported as a harness finding and the arm is not scored as "low".

If Q48 at high clears the E156 bar (Q6), E156 runs at low too, so the larger changes also get a high-v-low pair.

## Amendment 3 (2026-12-04 13:15Z, before the run) - production Flash-Next on the same 15 fixes

Owner asked how Qwen4's speed compares with Flash-Next; the only Flash-Next E154 run (18 Nov, arm H) used the template
default thinking, not the production setting. Arm KFL (Halogen 0.18.23, community template, effort low = production
since 2026-11-13, F186/F187) runs the E154 bank only, window 20:50-22:20Z on 4 Dec (owner in the building 72 h; moved twice: 10 min gap after E199, then scene Knocknarea 19:55-20:40Z; resumable if unfinished),
raw `results/e198/raw-kfl/`.

**Q10:** KFL E154 `passed` >= 14 of 15.
**Q11:** KFL mean `wall_time` below 300 s (F187's 0.30x applied to arm H's 623 s gives ~190 s; this is a different
bank from F187's, so the bar is loose).
Comparison read: KFL v Q44 (159 s) and Q48L (155 s) on mean wall_time; a gap under ~15% is not called (one run each).

## Amendment 4 (2026-12-05 01:50Z, before either run) - KFL rerun, and Q44 on the larger changes

1. **KFL rerun.** Its 4 Dec window ran l5, pr1 and tool use but 0 coding tasks: the runner sent KFL down the
   suites-only branch (fixed in eadfc9cb). Window Sat 5 Dec 07:55-09:30Z, coding only, same raw dir. Q10 and Q11
   stand unchanged. The KFL suite scores already in raw-kfl/ are reported but were not predicted.
2. **Q44 (Q4_K_M, default thinking) on E156**, window Sat 5 Dec 09:35-12:35Z, raw `results/e198/raw-e156/`. Why: the
   owner set "switch production only when materially better" (5 Dec ~01:35Z), and Q4_K_M is the file production would
   serve; Q48 (Q8_0) and Q48L both scored 8/10 against production's 9/10.
   **Q12:** Q44 E156 `passed` >= 7 of 10.
   **Q13:** Q44 E156 total `wall_time` below Q48's 7,010 s. A gap under ~15% is not called (one run each).
