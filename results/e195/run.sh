#!/usr/bin/env bash
# File: results/e195/run.sh
# Purpose: Run (or resume) E195's ten OpenRouter arms, cheapest first: speed, memory-keeping, tool use. Prereg results/e195-prereg.md.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Per arm, start tools/cloud_proxy.py on 127.0.0.1:8195 (pinned ZDR hosts, per-arm USD ceiling, ledger under
# results/e195/ledger), run the three passes (each skipped when its output is complete), stop the proxy, commit and
# push that arm's files (bank both sides). Cloud only: no GPU, no local engine. Rerun the same command to resume.
set -u
R=/home/bench/sparkbench
cd "$R" || exit 1
PORT=8195
URL=http://127.0.0.1:$PORT
ARMS=(
  "NL|nvidia/nemotron-3.5-lightning|DeepInfra,Fireworks|0.60"
  "G4|google/gemma-4-26b-a4b-it|PrimeIntellect,Io Net|0.60"
  "HF|tencent/hy4-flash|Pearl Research,Fireworks|0.60"
  "GF|z-ai/glm-5.3-flash|Nebius,Mistral|0.60"
  "GO|openai/gpt-oss-120b|Nebius,Together|0.60"
  "MF|minimax/minimax-m3.1-flash|Nebius,Together|0.60"
  "DF|deepseek/deepseek-v4.1-flash-1017|Nebius,Mistral|1.00"
  "Q27|qwen/qwen3.8-27b|Nebius,Cerebras|1.20"
  "G53|z-ai/glm-5.3|Nebius,Mistral|2.00"
  "K3|moonshotai/kimi-k3|Nebius,Together|3.50"
)
stamp() { printf '%s %s\n' "$(date -u +%H:%M:%SZ)" "$*"; }
n_json() { python3 -c "import json,sys;d=json.load(open(sys.argv[1]));print(len(d['results'] if 'results' in d else d))" "$1" 2>/dev/null || echo 0; }
mkdir -p results/e195/ledger results/e195/memory results/e195/raw
for spec in "${ARMS[@]}"; do
  IFS='|' read -r arm model prov cap <<<"$spec"
  [ -n "${ONLY:-}" ] && [ "$arm" != "$ONLY" ] && continue
  mkdir -p "results/e195/raw/$arm"
  ledger=results/e195/ledger/$arm.jsonl
  python3 tools/cloud_proxy.py --listen $PORT --model "$model" --provider "$prov" --zdr --ctx 131072 \
    --ledger "$ledger" --usd-ceiling "$cap" >>"results/e195/raw/$arm/proxy.log" 2>&1 &
  ppid=$!
  for _ in $(seq 1 20); do python3 -c "import urllib.request;urllib.request.urlopen('$URL/health',timeout=2)" 2>/dev/null && break; sleep 1; done
  stamp "$arm ($model via $prov, ceiling \$$cap) proxy pid $ppid"
  if [ -s "results/e195/raw/$arm/speed.json" ]; then stamp "$arm speed: done, skipped"; else
    timeout 3600 python3 tools/e195_speed.py --label "$arm" --base "$URL" --out "results/e195/raw/$arm/speed.json" \
      >>"results/e195/raw/$arm/speed.log" 2>&1
    stamp "$arm speed rc=$? $(tail -1 "results/e195/raw/$arm/speed.log" | cut -c1-200)"
  fi
  if [ "$(n_json "results/e195/memory/out-$arm.json")" -ge 50 ]; then stamp "$arm memory: done, skipped"; else
    timeout 7200 python3 tools/run_e170.py --bank spikes/memory-tasks/bank_e170b.json --out results/e195/memory \
      run --arm "$arm" --url "$URL/v1/chat/completions" --model "$model" >>"results/e195/raw/$arm/memory.log" 2>&1
    stamp "$arm memory rc=$? $(tail -1 "results/e195/raw/$arm/memory.log" | cut -c1-200)"
  fi
  if [ "$(n_json "results/tool-use/E33-results-e195-$arm.json")" -ge 36 ]; then stamp "$arm tool use: done, skipped"; else
    timeout 10800 var/tooluse-venv/bin/python3 tools/tooluse_harness_v2.py --base-url "$URL" --label "e195-$arm" \
      --model "$model" --runs 3 --max-rounds 4 --max-tokens 32768 --thinking default --resume \
      >>"results/e195/raw/$arm/tooluse.log" 2>&1
    stamp "$arm tool use rc=$? $(tail -1 "results/e195/raw/$arm/tooluse.log" | cut -c1-200)"
  fi
  kill "$ppid" 2>/dev/null; wait "$ppid" 2>/dev/null
  spent=$(python3 -c "import json,sys;print(round(sum(json.loads(l)['cost_usd'] for l in open(sys.argv[1])),4))" "$ledger" 2>/dev/null)
  stamp "$arm finished, spent \$$spent"
  paths=("results/e195/raw/$arm" "$ledger")
  for p in "results/e195/memory/out-$arm.json" "results/tool-use/E33-results-e195-$arm.json"; do [ -e "$p" ] && paths+=("$p"); done
  git add "${paths[@]}" && git commit -q -m "data(e195): arm $arm ($model) raw results, spent \$$spent" -- "${paths[@]}" \
    && git push -q && stamp "banked $arm" || stamp "WARNING: banking $arm failed - commit by hand"
done
stamp "all arms done"
