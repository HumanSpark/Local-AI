#!/bin/bash
# File: results/e186/resume_pass2.sh
# Purpose: Resume E186 at pass 2 (tool use) after the 22:21Z pause for a sparkscene render; coding pass 3 is complete.
# Project: sparkbench | Date: 2026-11-29
#
# Overview: Same env as /tmp/e186-final-resume.sh's pass 2 block; stops on any DeviceLost in the arm server logs.
set -u
R=/home/bench/sparkbench
cd $R
export E154_RAW=$R/results/e186/raw E154_TAG=e186
echo "=== $(date -Is) pass 2 tool use (resume after scene render) ==="
E186_TOOLUSE=1 E154_KW_SUITES=tooluse E154_TU_PREFIX=e186 tools/run_e154_arms.sh TF IF
rc=$?; echo "pass2 rc=$rc"
dl=$(grep -l -i "DeviceLost\|device lost" $E154_RAW/*.serverlog 2>/dev/null | head -1)
[ -n "$dl" ] && { echo "DEVICELOST in $dl - STOP"; exit 9; }
echo "=== $(date -Is) all passes complete ==="
