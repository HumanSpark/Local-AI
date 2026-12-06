#!/usr/bin/env bash
# File: results/e195/r3hard.sh
# Purpose: E195 amendment 3g - the 10 large changes (E167 bank) for the cheap arms that scored 15/15 on E154, after the Q38F rerun.
# Project: sparkbench | Date: 2026-12-02
#
# Overview: Hy4-Flash solved E167 10/10 for $0.23 (GPT-6.1 Sol 10/10 for $1.95), so the other 15/15 cheap arms get the
# same bank, cheapest first. Uses r3pairs.sh's functions (LIMIT $31, within the owner's EUR 30), 3600 s per task (the
# local runs' timeout), +$1.00 each. Waits for r3q38f.sh to finish so two runs never share a ledger. Body in main().
set -u
main() {
  cd /home/bench/sparkbench || exit 1
  while pgrep -f "results/e195/r3q38f.sh" >/dev/null; do sleep 120; done
  local src; src=$(sed -n '1,/^# Waits for/p' results/e195/r3pairs.sh)
  eval "$src"
  ORK="$(python3 /opt/vault/tools/vault_get.py SPARKBENCH_OPENROUTER_API_KEY)" || { stamp "FATAL: vault read failed"; exit 1; }
  export ORK
  local spec arm model prov
  for spec in "IM2|thinkingmachines/inkling-2-mini|PrimeIntellect,Io Net" "IS2|thinkingmachines/inkling-2-small|PrimeIntellect,Cloudflare" \
              "MMF|xiaomi/mimo-v2.6-flash|DeepInfra,Cohere" "GF|z-ai/glm-5.3-flash|Nebius,Mistral" \
              "DF|deepseek/deepseek-v4.1-flash-1017|Nebius,Mistral"; do
    IFS='|' read -r arm model prov <<<"$spec"
    fits 1.00 || { stamp "$arm e167 SKIPPED (budget: spent $(spent) + 1.00 > $LIMIT)"; continue; }
    TASK_TIMEOUT=3600 code_arm e167 "$arm" "$model" "$prov" 1.00 var/e167-tasks results/e167/bank.jsonl
  done
  unset ORK
  stamp "hard-bank queue done"
}
main "$@"
exit $?
