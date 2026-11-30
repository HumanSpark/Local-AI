<!--
# File: results/e188-prereg.md
# Purpose: Pre-registration for E188 - Inkling-2-Mini Unbound v3 on the harder coding bank (E156), the next rung after E187.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: E187 P5 held (14/15 on E154), so by the coding-bank ladder (E154 -> E156 -> E167) Unbound v3 climbs to E156:
# 10 harder tasks, 60-minute budget each, podman isolation, as every E156 arm. Same runtime, model, flags and thinking as
# E187's UV arm. Runner: tools/run_e154_arms.sh arm UV with the E156 bank. STATUS: FROZEN before any E188 model call.
-->

# E188 PRE-REGISTRATION - Unbound v3 on the harder coding bank

## In plain English

Yesterday's and today's coding test was the easier of our three banks, where most models now score near the top. The
second bank is ten harder fixes with an hour each. Production solved 9 of 10 there. This asks whether the new Inkling,
which thinks much less, keeps up on harder work or whether the short thinking starts to cost it.

## Setup

- Model, runtime, flags, thinking: identical to E187 UV (`/opt/models/staging/inkling-unbound-v3-halo`, prefix
  `/home/bench/ciru-e187`, `--mode single --context 131072 --seqs 1 --tools`, default thinking).
- Bank `results/e156/bank.jsonl` (10 tasks), `E154_TASK_TIMEOUT=3600`, `E154_ISOLATE=podman`, as every E156 arm.
- Env: `E154_BANK=results/e156/bank.jsonl E154_RAW=results/e188/raw E154_LEDGER_DIR=results/e188
  E154_TASKDIR=var/e188-tasks E154_TASK_TIMEOUT=3600 E154_ISOLATE=podman E154_TAG=e188`.
- Resumable (TEST-QUEUE rule 5); renders pause it. GPU lock taken by the runner.
- Kernel 7.0.0-44-generic; ~21 GiB weights, under F193's line.

## Reference arms (E156, results/e156-results.md)

Production H (Flash-Next on Halogen) 9/10, 3.50 h; T27 8/10; Sonnet 5.5 8/10; Opus 5.5 8/10; Qwen3-Coder Q 2/10.
No stock Inkling arm exists on E156, so this cannot separate Unbound from stock Inkling; it places Unbound against
production on the harder bank.

## Predictions (each names its field)

1. **P1 solves at least 6 of 10** (`results/e188/score.json` arms.UV.pass_count): the E187 coding miss was a quick wrong
   fix, so harder tasks should cost it some, but its 14/15 says it is a capable coder.
2. **P2 below production** (pass_count < 9).
3. **P3 faster than production in total** (sum of per-task `wall_time` < 3.50 h = 12,600 s), from the short thinking.
4. **P4 at least one quick wrong finish** (a failed task with `stop_reason` model-done and wall_time under 300 s): the
   E187 failure shape repeats on harder tasks.

With 10 tasks a 1-2 task difference is not evidence (E156's own caveat). Deviations are findings.
