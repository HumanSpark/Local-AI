#!/usr/bin/env bash
# File: results/e187/run_passes.sh
# Purpose: Run E187's three passes (speed+memory, tool use, coding) for arm UV, stopping on DeviceLost or a stop file.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Each pass is one tools/run_e154_arms.sh call (it opens and closes the relay bench window itself). Between
# passes: stop if any serverlog shows DeviceLost (reboot first, F193 rule), or if results/e187/STOP exists (a render
# needs the GPU). Prereg: results/e187-prereg.md.
set -u
R=/home/bench/sparkbench
cd "$R" || exit 1
export E154_RAW=$R/results/e187/raw E154_TAG=e187
rm -f "$R/results/e187/STOP"   # rerunning this script IS the resume (owner 2026-11-30); finished items skip
check() {
  local dl
  dl=$(grep -l -i "DeviceLost\|device lost" "$E154_RAW"/*.serverlog 2>/dev/null | head -1)
  [ -n "$dl" ] && { echo "DEVICELOST in $dl - STOP, reboot before any GPU load"; exit 9; }
  [ -e "$R/results/e187/STOP" ] && { echo "STOP file present - pausing at pass boundary"; exit 8; }
  return 0
}
n_json() { python3 -c "import json,sys;d=json.load(open(sys.argv[1]));print(len(d['results'] if 'results' in d else d))" "$1" 2>/dev/null || echo 0; }
# A finished pass is skipped outright on resume, so it does not reload the model just to skip every item.
if [ -s "$E154_RAW/UV/speed.json" ] && [ "$(n_json "$R/results/e187/memory/out-UV.json")" -ge 50 ]; then
  echo "=== pass 1 already complete, skipped ==="
else
echo "=== $(date -Is) pass 1 speed + memory ==="
E172_MEMORY=1 E172_MEMDIR=$R/results/e187/memory tools/run_e154_arms.sh UV
rc=$?; echo "pass1 rc=$rc"; check
fi
if [ "$(n_json "$R/results/tool-use/E33-results-e187-UV.json")" -ge 36 ]; then
  echo "=== pass 2 already complete, skipped ==="
else
echo "=== $(date -Is) pass 2 tool use ==="
E186_TOOLUSE=1 E154_KW_SUITES=tooluse E154_TU_PREFIX=e187 tools/run_e154_arms.sh UV
rc=$?; echo "pass2 rc=$rc"; check
fi
echo "=== $(date -Is) pass 3 coding ==="
tools/run_e154_arms.sh UV
rc=$?; echo "pass3 rc=$rc"; check
echo "=== $(date -Is) all passes complete ==="
