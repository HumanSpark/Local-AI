#!/usr/bin/env bash
# File: results/e188/run.sh
# Purpose: Run E188 (Unbound v3 on the E156 bank); rerun to resume (finished tasks skip).
# Project: sparkbench | Date: 2026-11-30
#
# Overview: One run_e154_arms.sh call, arm UV, E156 bank settings as every E156 arm. Pause: tools/bench_pause.sh results/e188/raw.
set -u
cd /home/bench/sparkbench || exit 1
E154_BANK=results/e156/bank.jsonl E154_RAW=results/e188/raw E154_LEDGER_DIR=results/e188 E154_TASKDIR=var/e188-tasks \
  E154_TASK_TIMEOUT=3600 E154_ISOLATE=podman E154_TAG=e188 tools/run_e154_arms.sh UV
rc=$?; echo "e188 rc=$rc"
