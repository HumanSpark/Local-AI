#!/usr/bin/env bash
# File: results/e199/qlm_after_qab.sh
# Purpose: E199 amendment 1 - once the running QLM/QAB runner exits, add --preset=chat to the QLM arm and rerun QLM in the same window if time allows.
# Project: sparkbench | Date: 2026-12-04
#
# Overview: never edit a running bash script (it is read incrementally), so this waits for the runner pid to exit,
# patches tools/run_e154_arms.sh, syntax-checks it, and starts results/e199/window.sh QLM only if it is before 19:10Z
# (the e199-w1-stop timer pauses everything at 19:45Z; scene's slot starts 19:55Z). Log: results/e199/qlm_after_qab.log.
main() {
  local R=/home/bench/sparkbench pid=$1 LOG=/home/bench/sparkbench/results/e199/qlm_after_qab.log
  cd "$R" || exit 1
  while kill -0 "$pid" 2>/dev/null; do sleep 20; done
  printf '%s runner %s exited\n' "$(date -u -Is)" "$pid" >>"$LOG"
  sleep 60   # let window.sh finish its restore before we touch anything
  python3 - <<'PY' >>"$LOG" 2>&1
from pathlib import Path
p = Path("tools/run_e154_arms.sh"); t = p.read_text()
a = '--model="$Q4_LOOM_PKG" '
if "--preset=chat" not in t:
    assert t.count(a) == 1, t.count(a)
    t = t.replace(a, a + "--preset=chat ")
    p.write_text(t); print("patched --preset=chat")
PY
  bash -n tools/run_e154_arms.sh || { printf 'syntax check FAILED, not running\n' >>"$LOG"; exit 1; }
  if [ "$(date -u +%H%M)" -lt 1910 ]; then
    printf '%s starting window.sh QLM\n' "$(date -u -Is)" >>"$LOG"
    bash results/e199/window.sh QLM >>"$LOG" 2>&1
  else
    printf '%s too late for QLM tonight (after 19:10Z); next free window\n' "$(date -u -Is)" >>"$LOG"
  fi
}
main "$@"
