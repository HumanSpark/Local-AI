<!--
# File: results/e185-prereg.md
# Purpose: Pre-registration for E185 - the Tess-4.5 fine-tune of Inkling-2-Mini on E172's exact CIRU setup, quick quality and speed delta.
# Project: sparkbench | Date: 2026-11-28
#
# Overview: The owner asked on 2026-11-28 to rerun E172's IC setup with the Tess weights and compare quality and speed
# against IC, as a quick test, not an extensive one. One new arm, TC. It uses the same runtime (ciru-e172 prefix, CIRU
# v1.4.0 fork + overlay, prebuilt binaries removed), the same serve flags and the same two workloads as IC, so the model
# is the only intended change. Runner: tools/run_e154_arms.sh arm TC. STATUS: FROZEN before any TC model call.
-->

# E185 PRE-REGISTRATION - Tess-4.5 vs Inkling-2-Mini, same engine

## In plain English

Tess-4.5 is a community fine-tune of Inkling-2-Mini. Its author says it makes the model more useful and smarter. Last
week we measured Inkling-2-Mini on the CIRU engine. This test runs Tess on the same engine, with the same settings and
the same two tests: the speed test and the 50 memory-keeping jobs. Any difference is then down to the fine-tune. It
is the quick version: no coding bank.

## Start conditions (2026-11-28 ~16:00Z)

1. The owner gave the go in this session ("probably safe to run that now"). This overrides the away rule for this one
   test. TC is ~21 GiB, well under F193's ~60 GiB edge. The reboot rule still applies: after any DeviceLost, stop,
   record, and run no further GPU loads.
2. Kernel `7.0.0-44-generic`, Livepatch `nothing-to-apply`. **E172 ran on 7.0.0-43** (F57), so the speed delta carries
   a kernel change as well as the model change. Quality is not expected to depend on it.
3. Before each GPU start: `podman ps -q` empty, no llama-server, and scene (sparkscene) told.

## Arm

| Arm | Weights | Engine and flags |
|---|---|---|
| TC | `jcbtc/Tess-4.5-26B-A3B-CIRU-Halo-Agent-gfx1151` @ `833dd7e97c5cfcae2b9e439cba46171364f58b95` (base `migtissera/Tess-4.5-26B-A3B`, itself from `thinkingmachines/Inkling-2-Mini`), Apache-2.0, `/opt/models/staging/tess-4.5-ciru` | IDENTICAL to E172 IC: `/home/bench/ciru-e172/prefix/serve.sh --mode single --context 65536 --seqs 1 --tools` (DSpark K=7). The package's own newer overlay, its prebuilt `hip_inkling_*.so` and its patched `libhsa-runtime64.so.1` are NOT used and were not fetched. |

Reference: E172 IC (`results/e172/raw/IC/`, `results/e172/memory/score.json` arm IC). Not re-run.

## Workloads (as IC)

1. **Memory jobs + thinking-on speed:** `E172_MEMORY=1`, `E172_MEMDIR=results/e185/memory`. Speed via `tools/e163_speed.py
   --thinking-off kwargs` -> `results/e185/raw/TC/speed.json`, then the E170b bank (sha256 `0ba83e41...`, 50 tasks,
   temperature 0, `max_tokens` 16,384, default thinking, same grader) -> `results/e185/memory/score.json`.
2. **Minimum-thinking speed:** `E172_SPEEDREDO=1 E172_TOFF=min-thinking` -> `results/e185/raw/TC/speed-off.json`.

## Scored fields

- `TC.speed-off.D1500.decode_tps`, `TC.speed-off.P8K.prefill_tps` (min-thinking), and `TC.speed.*` (thinking-on): `summary`.
- `TC.e170b.extract_f1`, `.update_exact`, `.median_s_task`: `results/e185/memory/score.json`.

IC reference values: speed-off D1500 decode 57.49, P8K prefill 1,955.6; thinking-on D1500 decode 64.31; E170b extract F1
0.993, update exact 17/20, median 8.34 s/task.

## Predictions (each names its field)

1. **P1 the fine-tune does not improve memory updates.** `TC.e170b.update_exact` <= 17.
2. **P2 extraction accuracy holds.** `TC.e170b.extract_f1` >= 0.95.
3. **P3 no speed difference beyond spread.** `TC.speed-off.D1500.decode_tps` within 15% of 57.49 (48.9-66.1). The
   speculative-decode spread rule is ~15%. A larger drop would point at a drafter tuned to the base model, not Tess.
4. **P4 Tess is not faster per memory job.** `TC.e170b.median_s_task` >= 8.34.

## Limits known now

- One run per arm (n=1). Speed calls need a gap beyond ~15% to count.
- Quick test by owner's choice: no coding bank, no tool-use suites, so "smarter" is tested only on memory jobs.
- Kernel differs from E172 (start condition 2).

## Amendments
- **A1 (2026-11-28 16:15Z, after TC's first start failed, before any TC model call):** TC died in 1 s at startup:
  `inkling-ciru: missing fitted expert weights for layer 6; download the full bundle`. The E172 runtime (CIRU v1.4.0)
  needs fitted expert banks `optimized-weights/experts/layer{6,12,17}.pt`, which the Inkling pack ships and the Tess
  pack (built for CIRU v1.6.0, which keeps layers 0-19 as source NVFP4) does not. No request was served. Change, so the
  checkpoint stays the ONLY difference: both models run on the same E172 runtime with its own `--original-weights`
  switch (original checkpoint files only, no fitted banks). TC = Tess + `--original-weights`; new arm **IO** = Inkling
  (`/opt/models/staging/inkling-2-mini-ciru`) + `--original-weights`, same workloads. IO, not E172's fitted IC, is
  now the reference for every prediction; IC's figures are reported beside it as context. Predictions keep their
  fields and thresholds, but "IC's value" now reads "IO's value" (P1 `TC.e170b.update_exact` <= `IO.e170b.update_exact`;
  P3 `TC.speed-off.D1500.decode_tps` within 15% of IO's; P4 `TC.e170b.median_s_task` >= IO's). P2 is unchanged.
  Cost: one extra arm, about 20-30 min more GPU.
- **A2 (2026-11-28 16:20Z, after TC and IO both failed at load, before any model call):** CIRU v1.4.0's
  `--original-weights` path has a bug, so it has never worked. `serve.sh` exports `INKLING_AMD_EXPERT_BANK=` (an EMPTY
  string), and `moe.py` only skips the fitted bank when the variable is `None`, so it still opens `layer6.pt`
  (`FileNotFoundError: 'layer6.pt'`, both arms; logs `results/e185/raw/{TC,IO}.serverlog`). Fix, one line in the
  runtime, applied to BOTH arms alike: `ciru-e172/prefix/vllm-src/vllm/models/inkling2/amd/moe.py:499` reads
  `os.getenv("INKLING_AMD_EXPERT_BANK") or None` (original kept at `ciru-e172/moe.py.orig-v1.4.0`). The fitted path
  E172 used (non-empty bank) is unchanged. No prediction changes.
