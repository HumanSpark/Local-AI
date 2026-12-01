#!/usr/bin/env bash
# File: results/e194/run.sh
# Purpose: Run (or resume) E194 - Halogen 0.18.23 (HS) vs 0.21.0 (H21): speed + temperature-0 parity, three rounds.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Three runner calls (order HS H21 / H21 HS / HS H21); rerunning skips finished arms. Each round waits for
# the 1-minute load average to drop under 4 (amendment 1: up to 8 h, else the round is skipped). Prereg: results/e194-prereg.md.
set -u
cd /home/bench/sparkbench || exit 1
export E154_KW_SUITES=" " E154_PARITY=1 E154_TAG=e194 E154_LEDGER_DIR=results/e194
clear_30() {  # no quiet window in the next 30 min (a round takes ~15 min), so a round never runs into one
  python3 -c "
import sys; from datetime import datetime,timedelta,timezone; sys.path.insert(0,'tools'); import gpu
n=datetime.now(timezone.utc); sys.exit(any(gpu.active_window(n+timedelta(minutes=k)) for k in range(0,31,5)))"
}
quiet() {  # amendment 1 (results/e194-amendment-1.md): up to 8 h for load < 4, else skip the round
  for _ in $(seq 1 2880); do
    if awk '{exit !($1 < 4)}' /proc/loadavg && clear_30; then
      printf '%s round %s start: %s\n' "$(date -u +%FT%TZ)" "$1" "$(cat /proc/loadavg)" >> results/e194/load.log
      return 0
    fi
    sleep 10
  done
  printf '%s round %s SKIPPED: not quiet within 8 h (%s)\n' "$(date -u +%FT%TZ)" "$1" "$(cat /proc/loadavg)" >> results/e194/load.log
  return 1
}
quiet 1 && E154_RAW=results/e194/raw-r1 tools/run_e154_arms.sh HS H21; echo "e194 r1 rc=$?"
quiet 2 && E154_RAW=results/e194/raw-r2 tools/run_e154_arms.sh H21 HS; echo "e194 r2 rc=$?"
quiet 3 && E154_RAW=results/e194/raw-r3 tools/run_e154_arms.sh HS H21; echo "e194 r3 rc=$?"
