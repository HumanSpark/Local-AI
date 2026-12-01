<!--
# File: results/e193-prereg.md
# Purpose: Pre-registration for E193 - CIRU v1.7.1 with INT8 KV and the DFlash 2 drafter (the maker's tested pairing).
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Follow-up to E191. Arm I17D = I17 (INT8 KV default) + `--dflash2 /opt/models/staging/inkling-2-mini-dflash2`
# (incoai/Inkling-2-Mini-DFlash2 @ 4f9088ea, 989,975,616-byte model.safetensors, Apache-2.0, manifests/MANIFEST.md),
# replacing the bundled DSpark drafter. Passes and fields as E191. Comparison: E186 IF (v1.6.0, BF16 KV, DSpark) and
# E192 I17B. STATUS: FROZEN before any E193 model call.
-->

# E193 PRE-REGISTRATION - CIRU v1.7.1's 8-bit memory with the drafter it was tested with

## In plain English

CIRU's maker measured the new 8-bit memory only together with a different helper drafter, DFlash 2, and reports that
pairing as 38% faster than the old drafter on short answers. This runs exactly that pairing on our tests, to see
whether it starts, whether it is faster at our lengths, and whether accuracy holds.

## Setup

- `results/e193/run_passes.sh`: as `results/e191/run_passes.sh` with arm I17D and `results/e193/...` paths
  (`E154_TU_PREFIX=e193`). Drafter weights scanned by tools/download_gate.py before first use.

## Predictions (each names its field)

1. **P1 starts and serves:** `raw/I17D/speed.json` exists with `summary.D1500`.
2. **P2 short answers faster:** mean of `raw/I17D/speed.json` and `raw-r2/I17D/speed.json` `summary.D1500.decode_tps`
   >= 1.05 x 72.29 (IF) = 75.9.
3. **P3 32K faster:** the same mean of `summary.P32K.decode_tps` >= 1.05 x 53.06 (IF) = 55.7.
4. **P4 memory accuracy kept:** memory updates exact (`results/e193/memory/score.json`, scored as E186) >= 14/20.
5. **P5 tool use kept:** `results/tool-use/E33-results-e193-I17D.json` mean success >= 0.856.

If I17D fails to start, that is the result. Deviations are findings.
