<!--
# File: results/e192-prereg.md
# Purpose: Pre-registration for E192 - CIRU v1.7.1 with 16-bit KV (--kv-bf16) against v1.6.0, on stock Inkling-2-Mini.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Follow-up to E191 (I17 did not start: INT8 KV + DSpark drafter). Arm I17B = I17 + `--kv-bf16`: E186 IF's
# flags and fitted v1.6.0 weights on the v1.7.1 code (prefix /home/bench/ciru-e191). Passes and fields as E191.
# Comparison: E186 IF. STATUS: FROZEN before any E192 model call.
-->

# E192 PRE-REGISTRATION - CIRU v1.7.1 without its 8-bit memory

## In plain English

CIRU v1.7.1 would not start with its new 8-bit memory and the built-in drafter we use (E191). This runs the same
version with the memory switched back to 16 bits, which isolates everything else that changed between v1.6.0 and
v1.7.1. We expect it to start and to match v1.6.0 on speed and accuracy.

## Setup

- `results/e192/run_passes.sh`: as `results/e191/run_passes.sh` with arm I17B and `results/e192/...` paths: pass 1
  speed + 50-prompt memory bank, pass 2 tool use (36 x 3, `E154_TU_PREFIX=e192`), pass 3 speed round 2 (`raw-r2`).
- Prefix caching at the single-mode default (off), as E186 and E191.

## Predictions (each names its field)

1. **P1 starts and serves:** `raw/I17B/speed.json` exists with `summary.D1500`.
2. **P2 short answers no slower:** mean of `raw/I17B/speed.json` and `raw-r2/I17B/speed.json`
   `summary.D1500.decode_tps` >= 0.97 x 72.29 (IF) = 70.1.
3. **P3 32K no slower:** the same mean of `summary.P32K.decode_tps` >= 0.97 x 53.06 (IF) = 51.5.
4. **P4 memory accuracy kept:** memory updates exact (`results/e192/memory/score.json`, scored as E186) >= 14/20.
5. **P5 tool use kept:** `results/tool-use/E33-results-e192-I17B.json` mean success >= 0.856.

Deviations are findings.
