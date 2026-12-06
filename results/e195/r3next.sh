#!/usr/bin/env bash
# File: results/e195/r3next.sh
# Purpose: E195 amendment 3h - after the current :8198 eval queue ends, run what its old $27 guard skipped plus owed reruns; then flagship coding.
# Project: sparkbench | Date: 2026-12-02
#
# Overview: Owner raised the budget to EUR 40 today (held as USD 40 hard, guard $38). Step 1 waits for the running
# `r3eval.sh 8198` to exit, then reruns r3eval.sh 8198 over every remaining arm (finished suites skip): the flagships it
# skipped and the owed reruns (LF tool use, NN mt-long, Q9 mt-long, Q38F speed). Step 2 waits for r3hard.sh, then E154
# coding for the flagships, cheapest first, +$3.00 each, via r3pairs.sh's code_arm. Both stop at the $38 guard. Body in main().
set -u
main() {
  cd /home/bench/sparkbench || exit 1
  while pgrep -f "r3eval.sh 8198 IM2" >/dev/null; do sleep 60; done
  bash results/e195/r3eval.sh 8198 LF NN Q9 Q38F MMP MM3 DV4P Q397 ML4 HY4 NU ERGO >> results/e195/r3-eval-8198b.out 2>&1
  while pgrep -f "results/e195/r3(q38f|hard).sh" >/dev/null; do sleep 120; done
  local src; src=$(sed -n '1,/^# Waits for/p' results/e195/r3pairs.sh)
  eval "$src"
  ORK="$(python3 /opt/vault/tools/vault_get.py SPARKBENCH_OPENROUTER_API_KEY)" || { stamp "FATAL: vault read failed"; exit 1; }
  export ORK
  local spec arm model prov
  for spec in "MMP|xiaomi/mimo-v2.6-pro|DeepInfra" "MM3|minimax/minimax-m3|DeepInfra,Parasail" \
              "DV4P|deepseek/deepseek-v4-pro|DeepInfra,Relace" "ML4|mistralai/mistral-large-4-0|Mistral" \
              "NU|nvidia/nemotron-3-ultra-550b-a55b|DeepInfra,CoreWeave" "HY4|tencent/hy4|DeepInfra,Together" \
              "Q397|qwen/qwen3.5-397b-a17b|DeepInfra,Parasail" "ERGO|amazon/ergo-1.0|Amazon Bedrock,Morph"; do
    IFS='|' read -r arm model prov <<<"$spec"
    fits 3.00 || { stamp "$arm e154 SKIPPED (budget: spent $(spent) + 3.00 > $LIMIT)"; continue; }
    TASK_TIMEOUT=1200 code_arm e154 "$arm" "$model" "$prov" 3.00 var/e154-tasks results/e154/bank.jsonl
  done
  unset ORK
  stamp "flagship coding queue done"
}
main "$@"
exit $?
