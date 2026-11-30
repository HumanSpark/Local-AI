<!--
# File: results/e189-prereg.md
# Purpose: Pre-registration for E189 - E188 rerun with vLLM prefix caching on (one flag), to measure what the OFF default cost.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: E188 found Unbound v3 at 40.3 s per agent turn against production's 11.6 and, at scoring, that every CIRU arm
# ran with `enable_prefix_caching: False` (our `--mode single` default). E189 changes exactly one thing: arm UP = arm UV
# plus `--prefix-cache`. Same bundle, runtime, bank, budget, isolation. STATUS: FROZEN before any E189 model call.
-->

# E189 PRE-REGISTRATION - does prefix caching explain Unbound v3's slow turns?

## In plain English

On the hard coding bank the new Inkling thought far less than production but took longer, because every step of its
work was slow. We then found the engine was re-reading the whole conversation at every step, because a caching option
was off in the mode we start it in. This reruns the same ten tasks with that option on and nothing else changed. If
the re-reading was the cause, total time should drop well below production's 3.5 hours.

## Setup

- Arm UP: `serve.sh --model /opt/models/staging/inkling-unbound-v3-halo --mode single --context 131072 --seqs 1 --tools
  --prefix-cache` on `/home/bench/ciru-e187` (E187/E188 runtime). Default thinking.
- Bank `results/e156/bank.jsonl`, `E154_TASK_TIMEOUT=3600`, `E154_ISOLATE=podman`. Speed run first (no speed.json yet).
- Env: `E154_BANK=results/e156/bank.jsonl E154_RAW=results/e189/raw E154_LEDGER_DIR=results/e189
  E154_TASKDIR=var/e189-tasks E154_TASK_TIMEOUT=3600 E154_ISOLATE=podman E154_TAG=e189 tools/run_e154_arms.sh UP`.
- Resumable; renders pause it; GPU lock taken by the runner. Kernel 7.0.0-44-generic.
- Scored with `tools/score_e188.py --raw results/e189/raw/UP` (same pass rule; interrupted attempts excluded).

## Predictions (each names its field)

1. **P1 faster than production in total:** sum of per-task `wall_time` (score `arms.UV.wall_total_s` from the scorer run
   on UP) < 12,600 s. E188: 20,001 s.
2. **P2 turns at least twice as fast:** sum `wall_time` / sum `turns` <= 20.0 s (E188: 40.3 s).
3. **P3 same capability:** `pass_count` >= 7 (E188: 8; caching should not change what the model writes, and a 1-task
   difference on 10 tasks is noise).
4. **P4 decode unchanged:** `raw/UP/speed.json` `summary.D1500.decode_tps` within 3% of E188's 55.85 (54.2-57.5).

Deviations are findings. If the server fails to start with `--prefix-cache` in single mode, that is the result (the
option is unusable in this mode) and nothing else runs.
