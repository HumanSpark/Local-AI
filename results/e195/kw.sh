#!/usr/bin/env bash
# File: results/e195/kw.sh
# Purpose: E195 amendment 2 - light knowledge-work suites (E160 runners) on nine OpenRouter arms, cheapest first.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Per arm, start tools/cloud_proxy.py on 127.0.0.1:8196 (pinned ZDR hosts, per-arm ceiling, ledger
# results/e195/kw/ledger/<arm>.jsonl), run l5 pr1 writing mt-l4 mt-long h6-date (each skipped when its output exists),
# stop the proxy, commit + push the arm. Rerun to resume. Prereg results/e195-amendment-2.md.
set -u
R=/home/bench/sparkbench
cd "$R" || exit 1
PORT=8196
OUT=$R/results/e195/kw
LOG=$OUT/run.log
mkdir -p "$OUT/ledger"
ARMS=(
  "NL|nvidia/nemotron-3.5-lightning|DeepInfra,Fireworks|0.10"
  "G4|google/gemma-4-26b-a4b-it|PrimeIntellect,Io Net|0.10"
  "HF|tencent/hy4-flash|Pearl Research,Fireworks|0.15"
  "GF|z-ai/glm-5.3-flash|Nebius,Mistral|0.25"
  "GO|openai/gpt-oss-120b|Nebius,Together|0.20"
  "MF|minimax/minimax-m3.1-flash|Nebius,Together|0.25"
  "DF|deepseek/deepseek-v4.1-flash-1017|Nebius,Mistral|0.40"
  "Q27|qwen/qwen3.8-27b|Nebius,Cerebras|0.60"
  "G53|z-ai/glm-5.3|Nebius,Mistral|0.90"
)
SUITES="l5 pr1 writing mt-l4 mt-long h6-date"
stamp() { printf '%s %s\n' "$(date -u +%H:%M:%SZ)" "$*" | tee -a "$LOG"; }
common=(--port "$PORT" --ctx 131072 --max-tokens 32768 --thinking default)
for spec in "${ARMS[@]}"; do
  IFS='|' read -r arm model prov cap <<<"$spec"
  [ -n "${ONLY:-}" ] && [ "$arm" != "$ONLY" ] && continue
  d=$OUT/$arm; mkdir -p "$d"
  ledger=$OUT/ledger/$arm.jsonl
  python3 tools/cloud_proxy.py --listen $PORT --model "$model" --provider "$prov" --zdr --ctx 131072 \
    --ledger "$ledger" --usd-ceiling "$cap" >>"$d/proxy.log" 2>&1 &
  ppid=$!
  for _ in $(seq 1 20); do python3 -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:$PORT/health',timeout=2)" 2>/dev/null && break; sleep 1; done
  stamp "$arm ($model via $prov, ceiling \$$cap) proxy pid $ppid"
  for suite in $SUITES; do
    out=$d/$suite.json
    [ -s "$out" ] && { stamp "$arm $suite: done, skipped"; continue; }
    case "$suite" in
      l5|pr1) timeout 7200 python3 tools/run_ps_eval.py --model halogen-qwen3.8-flash-next --external \
                --label "e195-$arm-$suite" --tier "$suite" --out "$out" "${common[@]}" >>"$d/$suite.log" 2>&1 ;;
      writing) timeout 7200 python3 tools/run_writing_eval.py --model halogen-qwen3.8-flash-next --external \
                --label "e195-$arm-writing" --out "$out" "${common[@]}" >>"$d/$suite.log" 2>&1 ;;
      mt-l4|mt-long) timeout 7200 python3 tools/run_multiturn_eval.py --model halogen-qwen3.8-flash-next \
                --external --conversation "${suite#mt-}" --label "e195-$arm-$suite" --out "$out" "${common[@]}" \
                >>"$d/$suite.log" 2>&1 ;;
      h6-date) timeout 7200 python3 tools/run_h6_date_arm.py --model halogen-qwen3.8-flash-next \
                --base-url "http://127.0.0.1:$PORT" --tools on --tier l4-date --label "e195-$arm-h6" --out "$out" \
                --ctx 131072 --max-tokens 32768 --thinking default >>"$d/$suite.log" 2>&1 ;;
    esac
    rc=$?
    stamp "$arm $suite rc=$rc $(tail -1 "$d/$suite.log" | cut -c1-160)"
  done
  kill "$ppid" 2>/dev/null; wait "$ppid" 2>/dev/null
  spent=$(python3 -c "import json,sys;print(round(sum(json.loads(l)['cost_usd'] for l in open(sys.argv[1])),4))" "$ledger" 2>/dev/null)
  stamp "$arm finished, spent \$$spent"
  git add "$d" "$ledger" "$LOG" && git commit -q -m "data(e195): knowledge-work arm $arm ($model), spent \$$spent" -- "$d" "$ledger" "$LOG" \
    && git push -q && stamp "banked $arm" || stamp "WARNING: banking $arm failed"
done
stamp "kw all arms done"
