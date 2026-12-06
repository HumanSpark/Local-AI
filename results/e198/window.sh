#!/usr/bin/env bash
# File: results/e198/window.sh
# Purpose: Open one E198 bench window for the given arms, under router's conditions, and record the restore time.
# Project: sparkbench | Date: 2026-12-04
#
# Overview: Router 2026-12-02 08:25Z approved windows 09:00-13:15, 17:15-20:30 and 20:30-22:15Z with three conditions:
# (1) right before opening, list the timers and check gpu.py: if anything else holds or is queued for the GPU, skip the
# window, never jump ahead; (2) within a minute of chat-down, /health must say "maintenance", else abort (bench_pause
# runs `up`); (3) report the restore time (the runner's cleanup logs "relay restored, VERIFIED"). The hard stop at each
# window's end is a separate timer running tools/bench_pause.sh. Body in main() so a push cannot derail a run in flight.
# Usage: results/e198/window.sh ARM [ARM ...]
set -u
main() {
  local R=/home/bench/sparkbench
  cd "$R" || exit 1
  local LOG=$R/results/e198/windows.log RAW=${E198_RAW:-$R/results/e198/raw}   # E198_RAW: separate raw dir per bank
  stamp() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" | tee -a "$LOG"; }
  mkdir -p "$RAW"
  stamp "window request for: $*"
  systemctl --user list-timers --all 2>/dev/null | grep -E "sparkbench|sparkrouter|maeve|fleet|scene" >>"$LOG"
  local st; st="$(python3 tools/gpu.py status)"
  printf '%s\n' "$st" >>"$LOG"
  if [ "$(printf '%s\n' "$st" | head -1)" != free ] || printf '%s\n' "$st" | grep -q "queue "; then
    stamp "SKIPPED: GPU not free or someone is queued (router condition 1) - not jumping ahead"; exit 3
  fi
  rm -f "$RAW/STOP"
  # Amendment 1 (owner 12:45Z): coding first, then document questions, refuse/comply and tool use; no writing,
  # conversations or memory locally; Inkling runs l5 and pr1 only.
  export E154_RAW=$RAW E172_MEMDIR=$R/results/e198/memory E154_TU_PREFIX=e198 \
         E154_KW_SUITES="l5 pr1 tooluse" E196_PASSES="${E198_PASSES:-coding suites}" E196_IML_SUITES="l5 pr1"
  bash tools/run_e154_arms.sh "$@" >>"$R/results/e198/runner.out" 2>&1 &
  local rp=$!
  # Condition 2: once the runner reports the window open, /health must read maintenance within 60 s.
  local opened="" t
  for _ in $(seq 1 90); do
    grep -q "window open, VERIFIED" "$RAW/window.log" 2>/dev/null && [ "$(grep -c 'window open, VERIFIED' "$RAW/window.log")" -gt "${OPEN_BEFORE:-0}" ] && { opened=1; break; }
    kill -0 "$rp" 2>/dev/null || break
    sleep 10
  done
  if [ -n "$opened" ]; then
    local ok=""
    for t in $(seq 1 6); do
      [ "$(python3 -c "import sys;sys.path.insert(0,'tools');import gpu;print(gpu.chat_state())")" = maintenance ] && { ok=1; break; }
      sleep 10
    done
    if [ -z "$ok" ]; then stamp "ABORT: /health not 'maintenance' within 60 s of chat-down (router condition 2) - pausing (runs up)"
      bash tools/bench_pause.sh results/e198/raw >>"$LOG" 2>&1; exit 4; fi
    stamp "chat-down confirmed: /health maintenance"
  else
    stamp "window did not open (runner log: $(tail -1 "$RAW/window.log" 2>/dev/null))"
  fi
  wait "$rp"; local rc=$?
  stamp "runner exit rc=$rc; restore: $(grep -E 'relay restored|window open' "$RAW/window.log" | tail -2 | tr '\n' ' ')"
}
OPEN_BEFORE=$(grep -c "window open, VERIFIED" /home/bench/sparkbench/results/e198/raw/window.log 2>/dev/null || echo 0)
export OPEN_BEFORE
main "$@"
exit $?
