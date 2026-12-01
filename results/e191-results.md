<!--
# File: results/e191-results.md
# Purpose: Results of E191 - CIRU Halo v1.7.1 (INT8 KV by default) on stock Inkling-2-Mini: the engine did not start.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Scores results/e191-prereg.md (frozen 2969d53c, before any call). Arm I17 failed to load on all three
# passes (2026-12-01 04:05Z, 04:10Z, 04:14Z), the same traceback each time: results/e191/raw/I17.serverlog (passes 1
# and 2; pass 2 overwrote pass 1) and results/e191/raw-r2/I17.serverlog (pass 3). The prereg: "If I17 fails to start,
# that is the result."
-->

# E191 RESULTS - CIRU v1.7.1's 8-bit memory crashes with the DSpark drafter

## In plain English

CIRU's new version stores the model's working memory in 8 bits instead of 16, to fit more conversation in less RAM.
We ran it exactly as our previous CIRU arm, which uses CIRU's built-in "DSpark" drafter (the helper that guesses
ahead). It crashed while starting, three times out of three, before answering anything. The maker tested the 8-bit
memory only with a different drafter (DFlash 2), and the crash is inside the DSpark drafter's attention code, which
was handed 8-bit memory without the scale numbers needed to read it. So no speed, memory or tool-use result exists
for v1.7.1 here; the result is that this combination does not start.

## What happened

- Startup reaches KV cache set-up (`kv_cache_dtype=int8_per_token_head`, 160,152 tokens), then fails in the
  drafter's warm-up decode: `vllm/models/inkling2/amd/dspark.py:266` -> `ops/hip_runtime.py:2041`
  `hip_flash_rel_decode_split`: `k_scales.data_ptr()` on `None` (`AttributeError: 'NoneType' object has no attribute
  'data_ptr'`). The cache is `uint8`, so the INT8 branch runs, but no scale tensors reach the DSpark layers.
- Speculative config in the log: `{'method': 'dspark', 'num_speculative_tokens': 7, 'draft_sample_method': 'greedy'}`
  (E186 IF's flags, as preregistered).
- The runtime's code is v1.7.1: `hip_runtime.py` and `dspark.py` in /home/bench/ciru-e191 are byte-identical
  (cmp) to the v1.7.1 overlay. The launcher banner still prints "v1.7.0".
- The v1.7.1 README: INT8 KV "Pins `DFlash2` (`TRITON_ATTN`) to `kv_cache_dtype=bfloat16`", and every INT8 figure
  it reports is measured "+ DFlash2". No DSpark + INT8 result is claimed.

## Predictions

None scored: every prediction needs a served model. Deviation recorded as the result, per the prereg.

## What it changes

- v1.7.1 with its default INT8 KV is not usable with the DSpark drafter on our launch line. Two cheap ways forward,
  each a new prereg if wanted: v1.7.1 with `--kv-bf16` (isolates the code change from INT8), or v1.7.1 INT8 with
  DFlash 2 (the maker's tested pairing; needs the DFlash 2 draft weights, a download).
- Worth reporting upstream as a bug: the default launch (INT8 on) with the bundled DSpark drafter. Not verified with
  the maker's own unmodified serve.sh flags; our line adds `--mode single --context 131072 --seqs 1 --tools`.
