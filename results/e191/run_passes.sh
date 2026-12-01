#!/usr/bin/env bash
# File: results/e191/run_passes.sh
# Purpose: Run (or resume) E191's passes for arm I17: speed + memory, tool use, speed round 2. Prereg results/e191-prereg.md.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Each pass is one runner call; finished items skip on a rerun. Stops on DeviceLost (reboot first, F193).
set -u
R=/home/bench/sparkbench
cd "$R" || exit 1
export E154_TAG=e191 E154_LEDGER_DIR=$R/results/e191
dl() { grep -l -i "DeviceLost\|device lost" "$R"/results/e191/raw*/*.serverlog 2>/dev/null | head -1; }
n_json() { python3 -c "import json,sys;d=json.load(open(sys.argv[1]));print(len(d['results'] if 'results' in d else d))" "$1" 2>/dev/null || echo 0; }
if [ -s "$R/results/e191/raw/I17/speed.json" ] && [ "$(n_json "$R/results/e191/memory/out-I17.json")" -ge 50 ]; then
  echo "pass 1 done, skipped"
else
  E154_RAW=$R/results/e191/raw E172_MEMORY=1 E172_MEMDIR=$R/results/e191/memory tools/run_e154_arms.sh I17; echo "pass1 rc=$?"
fi
[ -n "$(dl)" ] && { echo "DEVICELOST - stop, reboot first"; exit 9; }
if [ "$(n_json "$R/results/tool-use/E33-results-e191-I17.json")" -ge 36 ]; then
  echo "pass 2 done, skipped"
else
  E154_RAW=$R/results/e191/raw E186_TOOLUSE=1 E154_KW_SUITES=tooluse E154_TU_PREFIX=e191 tools/run_e154_arms.sh I17; echo "pass2 rc=$?"
fi
[ -n "$(dl)" ] && { echo "DEVICELOST - stop, reboot first"; exit 9; }
E154_RAW=$R/results/e191/raw-r2 E186_TOOLUSE=1 E154_KW_SUITES=" " tools/run_e154_arms.sh I17; echo "pass3 rc=$?"
