#!/usr/bin/env bash
# File: results/e195/r3hy4.sh
# Purpose: Finish the HY4 (tencent/hy4) E154 coding arm, which stopped at its $3 per-arm cap after 9 of 9 attempted tasks.
# Project: sparkbench | Date: 2026-12-03
#
# Overview: Amendment 3l (owner 2026-12-03: "run them"). Reuses r3pairs.sh's code_arm, which skips finished tasks,
# moves the budget-exhausted record aside and adds at most +$3.00 on the arm's ledger. Stops at the global LIMIT guard.
set -u
main() {
  cd /home/bench/sparkbench || exit 1
  local src; src=$(sed -n '1,/^# Waits for/p' results/e195/r3pairs.sh)
  eval "$src"
  ORK="$(python3 /opt/vault/tools/vault_get.py SPARKBENCH_OPENROUTER_API_KEY)" || { stamp "FATAL: vault read failed"; exit 1; }
  export ORK
  fits 3.00 || { stamp "HY4 e154 rerun SKIPPED (budget: spent $(spent) + 3.00 > $LIMIT)"; exit 0; }
  TASK_TIMEOUT=1200 code_arm e154 HY4 tencent/hy4 "DeepInfra,Together" 3.00 var/e154-tasks results/e154/bank.jsonl
  unset ORK
  stamp "HY4 rerun done"
}
main "$@"
exit $?
