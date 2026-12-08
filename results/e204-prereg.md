# E204 pre-registration - hard coding set (E167 bank) rerun with an explicit per-turn budget

**Date:** 2026-12-06 (written ~23:20Z, before any run) | **Status:** PRE-REGISTERED

## In plain English

On the hard coding set (10 real changes from our own repos), production scored 5 of 10. Every one of its five failures
ended with a reply cut off by an 8,192-token limit. That limit comes from Halogen 0.18.23's default whenever a request
names no budget, and our harness never named one. So the 5 of 10 measured the limit, not the model (Rule 17; TEST-QUEUE
row O). This rerun gives production and Halogen Qwen4 the same explicit 65,536-token budget per turn. It answers two
questions: what production really scores on this set, and whether Halogen Qwen4 matches it before any production switch.

## Arms

| Arm | Setup |
|---|---|
| KFL | Production config: Qwen3.8 Flash-Next on Halogen 0.18.23 (production image), community chat template, effort low |
| HQ4 | Qwen4 35B-A3B ht4 on Halogen 0.22.0 (digest-pinned, as E203), default thinking (high) |

**Common:** `tools/run_e154_arms.sh KFL HQ4`, with `E154_BANK=results/e167/bank.jsonl E154_RAW=results/e204/raw
E154_LEDGER_DIR=results/e204 E154_TASKDIR=var/e167-tasks E154_TASK_TIMEOUT=3600 E154_TAG=e204 E154_MAX_TOKENS=65536
E196_PASSES=coding`, `--isolate podman`. Harness 2026-12-06.1 (records `length-cut`). One attempt per task. The run may
be paused (tools/bench_pause.sh) at quiet windows and resumed; finished tasks are skipped.

## Validity

A task counts only if its record shows the model ended it (not `length-cut`, `killed` or `harness-error`). Status comes
from the verify result in each record, never from an exit code (F216).

## Predictions (scored field: `pass_count` = tasks with `status == "pass"` in results/e204/raw/<arm>/)

- **P1:** KFL `pass_count` >= 6 (above E167's 5, once the cut is removed).
- **P2:** KFL `length_stops` total = 0 across its 10 records (the explicit budget removes the cut).
- **P3:** HQ4 `pass_count` within 1 of KFL `pass_count`.
- **P4:** HQ4 mean `wall_time` per task below KFL mean `wall_time` (Halogen Qwen4 was faster on every E203 test).

## Amendment 1 (2026-12-07 ~00:30Z, before either run): control and repeat

Owner 7 Dec: "I want to verify that. I want to know that for sure." One pass after the fix shows association, not cause.
Both runs use `results/e204/bank-cut5.jsonl` (sha256 prefix `595aecfb40bf972f`): the five tasks KFL's predecessor
failed in E167, each with one reply stopped at exactly 8,192 tokens (results/e167/raw/H.serverlog: 5 replies of
"mtp 8192 tok"; the 34 replies trimmed by the KV pool never used their whole trimmed budget, so none of those cut).

- **Control** (`results/e204/control/raw`, arm KFL, NO `E154_MAX_TOKENS`): the E167 condition on today's harness.
- **Repeat** (`results/e204/repeat/raw`, arm KFL, `E154_MAX_TOKENS=65536`): a second budgeted pass of the same five.

Predictions (scored fields in each task record):
- **P5:** control: at least 3 of 5 records show `length_stops` >= 1 or `stop_reason` == "length-cut", and the
  KFL.serverlog for the control shows replies of exactly "mtp 8192 tok".
- **P6:** control `pass_count` <= 2 of 5.
- **P7:** repeat `pass_count` >= 3 of 5, with 0 records showing a length stop.
Reading: P5+P6+P7 holding = the cap caused the E167 failures. P7 failing while P5 holds = the cap was present but the
failures are not reliably fixed by removing it (a capability limit as well).
Note: E167's production arm was H (Halogen 0.18.23, template default effort). KFL is today's production config
(community template, effort low). The control therefore tests whether the 8,192 cut reproduces on the config now in
production; it does not re-measure H itself. E205 reruns H (E168 bank) with the budget.
