<!--
# File: results/e194-prereg.md
# Purpose: Pre-registration for E194 - does Halogen 0.21 read long prompts slower than 0.18, and does it give the same answers?
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Follow-up to E190 (P3 falsified within noise). Arms HS (0.18.23, production's image) and H21 (0.21.0 +
# drafter-r2-ht4), same weights and flags as E190. Three rounds, order HS H21 / H21 HS / HS H21, each the E163 speed
# block plus tools/greedy_parity.py (20 fixed prompts, temperature 0, 256 tokens, thinking off). Starts only when the
# 1-minute load average is under 4. STATUS: FROZEN before any E194 model call.
-->

# E194 PRE-REGISTRATION - Halogen 0.21: long-prompt speed settled, and same answers?

## In plain English

E190 found Halogen 0.21 answers short questions 22% faster, but its long-prompt reading looked 7% slower with repeat
runs too far apart to tell. This repeats the speed test three times on a quiet machine, and checks that the new
version gives word-for-word the same answers as the old one when randomness is turned off. Same answers matter: the
new draft head should only make the engine faster, never change what it says.

## Setup

- `results/e194/run.sh`: `E154_KW_SUITES=" " E154_PARITY=1`, rounds into `results/e194/raw-r{1,2,3}`. Waits for
  load average (1 min) < 4 before each round; records `uptime` at each round start in `results/e194/load.log`.
- Parity control: HS against itself across rounds (r1 vs r2) is the noise floor for exact match on this engine.

## Predictions (fields: `raw-r{1,2,3}/<arm>/speed.json` `summary.<block>.<field>`; parity via `greedy_parity.py --compare`)

1. **P1 no prefill regression:** mean over 3 rounds of `summary.P32K.prefill_tps`, H21 >= 0.95 x HS.
2. **P2 short answers faster, replicated:** mean `summary.D1500.decode_tps`, H21 >= 1.05 x HS, AND the gap exceeds the
   larger of the two arms' max-min range over the rounds.
3. **P3 same answers:** exact matches, `raw-r1/H21/parity.jsonl` vs `raw-r1/HS/parity.jsonl`, >= (the HS r1-vs-r2
   control count) - 2, out of 20.

If H21 fails to start, that is the result. Deviations are findings. A production switch remains the owner's call.
