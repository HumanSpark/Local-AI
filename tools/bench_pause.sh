#!/usr/bin/env bash
# File: tools/bench_pause.sh
# Purpose: Pause a running tools/run_e154_arms.sh cleanly so the same command resumes it later, losing only the item in flight.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Owner 2026-11-30: "interrupt and then restart benchmarks and ... pick up where we were ... as if it hadn't
# been interrupted". Reads <raw dir>/runner.pid (written by run_e154_arms.sh), drops a STOP file beside it so a
# multi-pass wrapper (results/<exp>/run_passes.sh) also stops at its next boundary, sends TERM to any wrapper that
# names the raw dir and to the runner, and waits (bounded) for the runner's EXIT trap to stop the engine, restore and
# verify the relay and drop the GPU lock. A record the pause itself cut with a connection error is moved aside so it
# reruns. Resume = rerun the original command (or the wrapper); finished items skip.
# Usage: tools/bench_pause.sh results/e187/raw
set -uo pipefail
raw=${1:?usage: tools/bench_pause.sh <raw dir, e.g. results/e187/raw>}
pidf="$raw/runner.pid"
[ -s "$pidf" ] || { echo "no runner.pid in $raw - hint: nothing is running there, or it predates bench_pause (kill its PID by hand)"; exit 2; }
pid=$(cat "$pidf")
kill -0 "$pid" 2>/dev/null || { echo "runner $pid is not running (stale pid file removed)"; rm -f "$pidf"; exit 2; }
touch "$(dirname "$raw")/STOP"
# Wrappers first, so they do not launch the next pass when the runner exits. Matched by their script path, never by a
# pattern that could match this script's own command line.
for w in $(pgrep -f "$(dirname "$raw")/run_passes.sh"); do kill -TERM "$w" 2>/dev/null && echo "wrapper $w: TERM"; done
kill -TERM "$pid" && echo "runner $pid: TERM, waiting for its cleanup (engine stop, relay restore + verify, lock drop)"
for i in $(seq 1 60); do
  kill -0 "$pid" 2>/dev/null || break
  sleep 5
  [ $((i % 6)) -eq 0 ] && echo "  still cleaning up after $((i * 5)) s"
done
if kill -0 "$pid" 2>/dev/null; then echo "runner $pid still alive after 300 s - hint: read $raw/window.log"; exit 1; fi
# The pause stops the engine under the task in flight. The harness usually writes that as "killed", but when the engine
# goes first it writes status fail, stop reason "model-error", error "Connection error." - an interruption that would
# be scored as a model failure and never rerun (E205, 8 Dec 00:33Z). Only records written in the last 3 minutes, so a
# real engine crash earlier in the run keeps its record.
find "$raw" -mindepth 2 -maxdepth 2 -name '*.json' ! -name '*.interrupted-*' -mmin -3 2>/dev/null | while read -r f; do
  if grep -q '"stop_reason": *"model-error"' "$f" && grep -q '"error": *"Connection error\."' "$f"; then
    mv "$f" "${f%.json}.interrupted-$(date +%H%M%S).json" && echo "moved aside (cut by this pause, will rerun): $f"
  fi
done
grep -E "relay restored|VERIFIED|FAIL" "$raw/window.log" | tail -2
python3 /home/bench/sparkbench/tools/gpu.py status
echo "paused. resume: rerun the same command (remove $(dirname "$raw")/STOP first if you use a run_passes.sh wrapper)"
