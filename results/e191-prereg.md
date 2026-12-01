<!--
# File: results/e191-prereg.md
# Purpose: Pre-registration for E191 - CIRU Halo v1.7.1 (INT8 KV cache by default) against v1.6.0 on stock Inkling-2-Mini.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Arm I17 = E186 arm IF exactly (fitted v1.6.0 weights at /opt/models/staging/inkling-2-mini-ciru-v16,
# `--mode single --context 131072 --seqs 1 --tools`, default thinking), on the v1.7.1 code (prefix
# /home/bench/ciru-e191, pack @ b1a5c2d6), whose serve.sh makes INT8 per-token-head KV the default. Comparison:
# E186 IF (same box, kernel, venv, fork commit; v1.6.0 overlay, BF16 KV). Passes: speed + memory bank, tool use, a
# second speed round. No coding pass. STATUS: FROZEN before any E191 model call.
-->

# E191 PRE-REGISTRATION - CIRU v1.7.1's 8-bit memory for stock Inkling

## In plain English

The CIRU author's new version stores the model's working memory in 8 bits instead of 16 by default. He says that
fits 1.73x as much and makes long answers 21% faster at 170,000 tokens. Our tests use up to 32,000. This checks
whether it is faster at our lengths, and whether the smaller memory costs any accuracy on the memory jobs and the
tool-use suite, against the same model on the previous version.

## Setup

- `results/e191/run_passes.sh`: pass 1 `E172_MEMORY=1` (speed + 50-prompt memory bank) into `results/e191/raw`;
  pass 2 `E186_TOOLUSE=1 E154_KW_SUITES=tooluse E154_TU_PREFIX=e191` (36 tasks x 3); pass 3 speed round 2 into
  `results/e191/raw-r2`. Prefix caching stays at the single-mode default (off), as in E186, so only the version
  changes (F209 matters for multi-turn coding, not for these single requests).
- Runs after 02:50 UTC and after E190, unattended. Resumable; renders pause it; GPU lock taken by the runner.

## Predictions (each names its field)

1. **P1 short answers no slower:** mean of `raw/I17/speed.json` and `raw-r2/I17/speed.json` `summary.D1500.decode_tps`
   >= 0.97 x 72.29 (IF) = 70.1.
2. **P2 faster at 32K:** the same mean of `summary.P32K.decode_tps` >= 1.05 x 53.06 (IF) = 55.7.
3. **P3 memory accuracy kept:** memory updates exact (`results/e191/memory/score.json`, scored as E186) >= 14/20
   (IF 15/20).
4. **P4 tool use kept:** `results/tool-use/E33-results-e191-I17.json` mean success >= 0.856 (IF 0.889 minus E187's
   margin).

Deviations are findings. If I17 fails to start, that is the result.
