<!--
# File: results/e187-prereg.md
# Purpose: Pre-registration for E187 - Inkling-2-Mini Unbound v3 (CIRU Halo v1.7.0 bundle) against E186's Inkling arm: speed, thinking length, memory jobs, tool use, first coding bank.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Owner relayed the CIRU author's post (2026-11-28) claiming the Unbound v3 bundle is as fast or faster with
# "way shorter thinking" and the same outcomes. One new arm, UV, run with IF's exact flags and harness; the comparison
# is E186's IF arm (2026-11-29, same box, kernel, venv, vLLM fork commit and transformers pin). Runner:
# tools/run_e154_arms.sh arm UV. STATUS: FROZEN before any UV model call.
-->

# E187 PRE-REGISTRATION - Inkling-2-Mini Unbound v3 vs E186 Inkling

## In plain English

The CIRU author says his new "Unbound v3" Inkling is faster, thinks for much less time, and gets the same results.
His own model page backs a smaller claim than his post: about 16% faster, with no thinking-length figures. We run it
on exactly the tests and settings we used for the normal Inkling yesterday, and see whether it is faster, whether it
really thinks less, and whether it loses anything for it.

## What changes against E186's IF arm (declared confound)

The bundle changes weights AND runtime together, as a user receives it. Both are named; the test cannot split them.
1. Weights: `nokeepai/Inkling-2-Mini-Unbound` v3.1 (refusals removed, plus an anti-overthinking LoRA per the upstream
   card) instead of stock Inkling-2-Mini; its own Coda C1 v3 fit for layers 20-23.
2. Runtime overlay: CIRU Halo v1.7.0 (this bundle) instead of v1.6.0 (Tess pack). Same vLLM fork commit `b1dcc9e6`,
   transformers `6173a2f6`, venv (vllm 0.34.0+rocm100, torch 2.13.0+rocm10.0.0). Prefix `/home/bench/ciru-e187`,
   built by `results/e187/build_e187_runtime.sh` (E186's script, package path changed). As in E172/E186 both prebuilt
   binaries are excluded from the prefix (HIP kernels JIT-built from the shipped `.hip`; stock ROCm 10 SDK ROCr).

Model: `jcbtc/Inkling-2-Mini-Unbound-v3-CIRU-Halo-Agent-gfx1151` @ `2fcacfb6`, `/opt/models/staging/inkling-unbound-v3-halo`
(manifest 6506540e; 90 sha256 verified; gate clear).

Serve flags (identical to IF): `serve.sh --mode single --context 131072 --seqs 1 --tools` (DSpark K=7, fitted weights
auto-detected). Thinking: default. Same harness files as E186.

## Start conditions

1. Owner in the building today (2026-11-30: "I'm in the building today. We can do risky testing."). Weights ~21 GiB,
   well under F193's ~60 GiB edge. After any DeviceLost: stop, record, reboot before any further GPU load.
2. Kernel `7.0.0-44-generic` (same as E186). Before each GPU start: no render container, scene told; relay down via
   the runner's bench window and restored at the end.

## Passes (fastest first)

1. Speed (`tools/e163_speed.py`, as E186) + E170b memory bank: `E172_MEMORY=1 E172_MEMDIR=results/e187/memory`.
2. Tool use (E33 v3, 36 tasks x 3): `E186_TOOLUSE=1 E154_KW_SUITES=tooluse E154_TU_PREFIX=e187`.
3. E154 coding bank (15 tasks).
All with `E154_RAW=results/e187/raw E154_TAG=e187`.

## E186 IF baselines (read from E186's files)

| Measure | IF | Source |
|---|---|---|
| D1500 decode tok/s | 72.29 | `results/e186/raw/IF/speed.json` summary.D1500.decode_tps |
| Memory bank output tokens, 50 calls | 77,579 (median 687.5) | `results/e186/memory/out-IF.json` sum of usage.completion_tokens |
| Memory updates exact | 15/20 | `results/e186/memory/score.json` |
| Tool use mean success | 0.889 | `results/e186/raw/IF/tooluse.json` |
| Coding passed | 15/15 | `results/e186/score.json` |
| Coding wall time, 15 tasks | 9,653 s (median 601 s) | sum of wall_time in `results/e186/raw/IF/*.json` |

Thinking length is read from output tokens (they include the reasoning) on the memory bank, whose 50 prompts are
identical across arms; coding wall time is the second, cruder read (it mixes thinking length and decode speed).

## Predictions (each names its field)

1. **P1 faster decode:** `UV speed.json summary.D1500.decode_tps` >= 80.0 (card: 85.07 vs 73.21 stock; IF measured 72.29).
2. **P2 much shorter thinking:** sum of `usage.completion_tokens` in `results/e187/memory/out-UV.json` <= 54,305 (70% of IF's 77,579).
3. **P3 memory accuracy holds:** UV memory updates exact (`results/e187/memory/score.json`) >= 14/20.
4. **P4 tool use holds:** `UV tooluse.json` mean success >= 0.856 (IF 0.889 minus 0.033, i.e. at most ~3.5 more failed task-runs of 108).
5. **P5 coding holds:** UV coding passed >= 14/15 (`results/e187/score.json`).
6. **P6 coding finishes faster:** sum of UV coding wall_time <= 7,240 s (75% of IF's 9,653 s).
7. **P7 no production switch:** production scores 1.0 on tool use (E165) and 15/15 coding; UV needs BOTH to replace it.
   Predicted: no switch.

Deviations are findings. Amendments are declared here before the run they affect.
