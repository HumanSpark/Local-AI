<!--
# File: results/e185-results.md
# Purpose: Results of E185 - Tess-4.5 (a fine-tune of Inkling-2-Mini) against Inkling-2-Mini on the same CIRU engine, quick test.
# Project: sparkbench | Date: 2026-11-28
#
# Overview: Scores the frozen predictions in results/e185-prereg.md (amendments A1, A2) from results/e185/raw/{TC,IO}/
# speed.json and speed-off.json and results/e185/memory/score.json. One run per arm. Kernel 7.0.0-44, Livepatch
# nothing-to-apply. Runtime: the E172 CIRU v1.4.0 prefix with one fix (A2), both models on --original-weights (A1).
-->

# E185 RESULTS - Tess-4.5 vs Inkling-2-Mini, same engine

## In plain English

Tess-4.5 is a community fine-tune of Inkling-2-Mini that claims to make it more useful and smarter. We ran both on
the same engine, with the same settings, on our 50 memory-keeping jobs and our speed test.

**Tess did a little better at the memory jobs and was no slower.** It got 17 of 20 memory updates exactly right
against Inkling's 15, and it answered every job. Inkling ran out of room on two extraction jobs: it used its whole
16,384-token allowance without producing an answer. Because of those two runaways, Inkling took 20.5 min for the
bank against Tess's 11.7 min. On the other 46 jobs the two scored the same.

Speed was the same within normal run-to-run variation: about 52-55 tok/s on a short prompt for both. The fine-tune
reuses Inkling's drafter unchanged (byte-identical file), and that drafter still works for Tess.

This is a quick test: one run each, memory jobs only, no coding or tool-use banks. It says Tess is at least as good
as Inkling here and possibly steadier. It does not show a large capability jump.

## Results

| Field | Tess (TC) | Inkling, original weights (IO) | E172 Inkling, fitted weights (IC, context) |
|---|---|---|---|
| E170b extract F1 | **0.993** (149 tp, 1 fp, 1 fn) | 0.966 (140 tp, 0 fp, 10 fn) | 0.993 |
| E170b extract valid | 30/30 | 28/30 (X12, X28: `finish_reason=length`, 16,384 tokens, empty answer) | 30/30 |
| E170b update exact | **17/20** | 15/20 (U08, U11 half-applied; U11 kept a stale value) | 17/20 |
| E170b median s/task | 8.0 | 9.92 | 8.34 |
| E170b total s | 701.8 | 1,230.2 | 784.9 |
| speed-off D1500 decode tok/s (min thinking) | 54.6 | 52.45 | 57.49 |
| speed-off P8K prefill tok/s | 1,741.2 | 1,746.4 | 1,955.6 |
| speed (thinking on) D1500 decode | 50.8 | 53.87 | 64.31 |
| speed (thinking on) P8K decode | 40.17 | 43.79 | 63.16 |
| speed (thinking on) P32K decode | 42.54 | 42.5 | 46.0 |

The four tasks where TC and IO differ are X12, X28, U08 and U11. Every other task scored identically.

## Predictions (scored against IO, per A1)

1. **P1 the fine-tune does not improve memory updates** (`TC.e170b.update_exact` <= `IO.e170b.update_exact`):
   17 vs 15. **FALSIFIED.** It is a two-task margin from one run.
2. **P2 extraction accuracy holds** (`TC.e170b.extract_f1` >= 0.95): 0.993. **HELD.**
3. **P3 no speed difference beyond spread** (`TC.speed-off.D1500.decode_tps` within 15% of IO's 52.45): 54.6, +4.1%.
   **HELD.**
4. **P4 Tess is not faster per memory job** (`TC.e170b.median_s_task` >= IO's 9.92): 8.0. **FALSIFIED.** The gap traces
   mostly to Inkling's two runaway tasks (197 s and 170 s); task-level times elsewhere are close.

## Deviations and notes

- **Original weights vs fitted (A1).** The Tess pack is built for CIRU v1.6.0 and lacks v1.4.0's fitted expert banks,
  so both arms ran original weights. IO is therefore not E172's IC. IO scored below IC on the same bank (0.966 vs
  0.993 F1, 15 vs 17 exact), and the whole F1 gap is the two runaways. One run cannot say whether that is the fitted
  weights or temperature-0 path luck.
- **Runtime fix (A2).** v1.4.0's `--original-weights` exported an empty expert-bank path and still opened `layer6.pt`.
  One-line fix in `moe.py`, applied to both arms.
- **Speed vs E172.** Both original-weight arms decode slower than E172's fitted IC (52-55 vs 57.5 min-thinking; 51-54
  vs 64 thinking-on). The fitted banks exist to cut memory traffic, so this is the expected direction. A kernel change
  (7.0.0-43 -> -44) also sits between the runs.
- **Thinking.** As in E172 (A5), neither model's thinking can be fully switched off; min-thinking used `effort0`
  (probe reasoning_chars 258 TC, 256 IO).
- **Banking.** The runner's strip step refused `speed-off.json` (it has no transcript to strip), so pass 2's files were
  committed by hand.

## Limits

n=1 per arm. Memory jobs only. Tess's author claims "real utility and intelligence" gains; this bank tests careful
extraction and updating, not reasoning or coding. The author's speed figures used CIRU v1.6.0, fitted weights and
DFlash 2, none of which ran here.

## What would change the next step

- If the owner wants Tess considered for any role: run the coding ladder's first bank (E154) and the tool-use suite on
  both, ideally on CIRU v1.6.0 (which serves Tess as packaged, fitted weights included). That needs the v1.6.0 runtime
  installed with its prebuilt `.so` rebuilt from the shipped `.hip` source and its three download-gate REVIEW hits read.
- The two Inkling runaways at 16,384 tokens repeat E170's "sometimes gives no answer". Tess had none in 50. A repeat
  run would show whether that holds.
