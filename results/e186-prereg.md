<!--
# File: results/e186-prereg.md
# Purpose: Pre-registration for E186 - Tess-4.5 vs Inkling-2-Mini on CIRU v1.6.0 with fitted weights: memory jobs, tool use and the first coding bank.
# Project: sparkbench | Date: 2026-11-29
#
# Overview: The fuller follow-up to E185 (quick test, original weights, CIRU v1.4.0). Owner go 2026-11-29 ("Run fuller
# test"). Two arms on ONE runtime, the CIRU v1.6.0 prefix /home/bench/ciru-e186, so the checkpoint is the only
# intended difference. Runner: tools/run_e154_arms.sh arms TF IF. STATUS: FROZEN before any TF/IF model call.
-->

# E186 PRE-REGISTRATION - Tess-4.5 vs Inkling-2-Mini, CIRU v1.6.0, fitted weights

## In plain English

The quick test (E185) found the Tess fine-tune a little better than Inkling at memory jobs and no slower, but it ran on
an older engine without the tuned weights both packages are built for. This test runs both models as packaged, on the
engine they were built for, and adds the two things the quick test skipped: our tool-use suite and our first coding
bank. If Tess is genuinely smarter, it should show here.

## Start conditions (2026-11-29 ~16:00Z)

1. Owner present (back in the building 2026-11-29) and gave the go. Each arm is ~21-23 GiB weights + 21 GiB KV, well
   under F193's ~60 GiB edge. After any DeviceLost: stop, record, reboot before any further GPU load.
2. Kernel `7.0.0-44-generic` (same as E185). Before each GPU start: no podman render container, no llama-server, and
   scene (sparkscene) told.

## Arms

| Arm | Weights | Runtime |
|---|---|---|
| TF | `jcbtc/Tess-4.5-26B-A3B-CIRU-Halo-Agent-gfx1151` @ `833dd7e9` (as E185), base + `optimized-weights/final-layers/layer20-23-c1` (WEIGHTS.sha256 verified 2026-11-29) | ciru-e186 |
| IF | `jcbtc/Inkling-2-Mini-CIRU-Halo-Agent-gfx1151` @ `48e65d56` (v1.6.0): base files byte-identical to E172/E185's pack (WEIGHTS.sha256 lines match), plus the v1.6.0 refit `final-layers/layer20-23-c1` (new sha256, fetched 2026-11-29); `/opt/models/staging/inkling-2-mini-ciru-v16` (base files symlinked) | ciru-e186 |

**Runtime ciru-e186** (built by a script mirroring the package `install.sh`): CIRU vLLM fork `b1dcc9e6` (fetched by
git at that commit) + the Tess pack's v1.6.0 overlay; Transformers `6173a2f6` and the vLLM 0.34.0+rocm100 venv reused
from E172 (same pins the v1.6.0 installer checks). As in E172, both prebuilt binaries are excluded: the
`hip_inkling_gfx1151_*.so` is not present, so the loader JIT-builds it from the shipped `.hip` source with ROCm 10
`hipcc`; the patched `libhsa-runtime64.so.1` is replaced by the stock ROCm 10 SDK ROCr (E172's `rocr-env.sh`). The
Inkling repo's own v1.6.0 runtime differs from the Tess pack's in three files (`moe.py`, `install.sh`, `serve.sh`);
using the Tess pack's for both keeps the runtime identical across arms.

Serve flags (both): `serve.sh --mode single --context 131072 --seqs 1 --tools` (DSpark K=7, fitted weights
auto-detected). Context is 128K, not E185's 64K, so long coding loops are not cut short; the KV pool is therefore
larger than E185's, a speed confound noted for any E185 comparison.

## Workloads (order: fastest first; each pass runs TF then IF)

1. **Memory + speed:** `E172_MEMORY=1 E172_MEMDIR=results/e186/memory` - `tools/e163_speed.py` (thinking-on) ->
   `raw/<arm>/speed.json`, then the E170b bank (50 tasks, temperature 0, 16,384 max tokens, as E185) ->
   `results/e186/memory/score.json`.
2. **Tool use:** `E186_TOOLUSE=1 E154_KW_SUITES=tooluse E154_TU_PREFIX=e186` - E33 suite v3 (36 tasks x 3 runs,
   max 4 rounds, temperature 0.2, default thinking) -> `raw/<arm>/tooluse.json`. Harness change: new `--model` flag
   (default `x`, unchanged for llama-server); CIRU's vLLM rejects any name but `main`.
3. **Coding:** E154 bank (15 tasks, podman isolation, 1,200 s per task) -> `raw/<arm>/<task>.json`, scored with the
   E154 scorer into `results/e186/score.json`.

All with `E154_RAW=results/e186/raw E154_TAG=e186`.

## Scored fields

- `<arm>.e170b.update_exact`, `.extract_f1`, `.extract_valid`, `.median_s_task`: `results/e186/memory/score.json`.
- `<arm>.tooluse.mean_success`: mean of `results[].success_rate` in `raw/<arm>/tooluse.json`.
- `<arm>.e154.pass_count`: E154 scorer over `raw/<arm>/`.
- `<arm>.speed.D1500.decode_tps` (thinking-on): `raw/<arm>/speed.json` summary.

## Predictions (each names its field)

1. **P1 Tess is not better at coding.** `TF.e154.pass_count` <= `IF.e154.pass_count`.
2. **P2 Tess is not better at tool use.** `TF.tooluse.mean_success` <= `IF.tooluse.mean_success` + 0.05.
3. **P3 Tess holds its memory-job edge.** `TF.e170b.update_exact` >= `IF.e170b.update_exact`.
4. **P4 Tess gives an answer on every extraction job.** `TF.e170b.extract_valid` = 30/30.
5. **P5 fitted weights restore speed.** `IF.speed.D1500.decode_tps` >= 61.9 (E185 IO 53.87 + 15%).
6. **P6 no speed difference between the models.** `TF.speed.D1500.decode_tps` within 15% of `IF.speed.D1500.decode_tps`.

## Limits known now

- n=1 per arm per bank; E154 has 15 tasks, so a 1-2 task gap is not evidence. Tool use runs 3x per task.
- Inkling's v1.6.0 refit means IF is not E172's IC or E185's IO; it is Inkling as its package ships today.
- E154 is the easiest coding bank (production passes 15/15); a ceiling tie is likely. The ladder's next rungs (E156,
  E167) only if a model clears E154 cleanly.

## Amendments
