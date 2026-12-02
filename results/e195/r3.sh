#!/usr/bin/env bash
# File: results/e195/r3.sh
# Purpose: E195 amendment 3 - more open-weights models (cheap first, then flagships), plus top-ups, under a $30 total.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Two queues, run as `r3.sh eval` and `r3.sh code` (each in its own background shell).
#   eval: (1) mt-long rerun at --ctx 262144 for the nine amendment-2 arms, then (2) each new arm in
#         results/e195/arms3.txt, in file order: speed, memory, tool use and the light knowledge-work set, all through one
#         tools/cloud_proxy.py on 127.0.0.1:8197 with that arm's eval cap.
#   code: waits for results/e195/coding.sh to finish, then the E154 bank (15 fixes) for G4's cap-stopped tasks, each new
#         arm in file order, top-ups for GF/GO/MF/DF if a cap stopped them, then the E167 hard bank (10 tasks) for every
#         arm with >= 14/15 on E154, cheapest first.
# Budget guard: before every arm or item, total spent (all E195 ledgers) + that item's cap must be <= $27.00, else it is
# skipped and logged "SKIPPED (budget)". $27 leaves room for the two queues running at once inside the owner's $30
# (EUR 30, owner 2026-12-01). ZDR on every call. Coding transcripts go to gitignored results/e195/transcripts/.
# Prereg: results/e195-amendment-3.md. Rerun the same command to resume: finished outputs are skipped.
set -u
R=/home/bench/sparkbench
cd "$R" || exit 1
OUT=$R/results/e195/r3
LOG=$OUT/run-$1.log
mkdir -p "$OUT/ledger"
LIMIT=27.00
stamp() { printf '%s %s\n' "$(date -u +%H:%M:%SZ)" "$*" | tee -a "$LOG"; }
spent() { python3 -c "
import json,glob
print(round(sum(json.loads(l)['cost_usd'] for f in glob.glob('$R/results/e195/**/*.jsonl',recursive=True) if '/ledger' in f for l in open(f) if l.strip()),4))"; }
fits() { python3 -c "import sys;sys.exit(0 if $(spent) + $1 <= $LIMIT else 1)"; }
bank() {  # bank <message> <paths...>
  local msg=$1; shift
  for _ in 1 2 3; do
    git add "$@" 2>/dev/null && git commit -q -m "$msg" -- "$@" && { git push -q; stamp "banked: $msg"; return 0; }
    sleep 7   # the other queue may hold the index lock
  done
  stamp "WARNING: banking failed: $msg"
}
start_proxy() {  # start_proxy <model> <hosts> <cap> <ledger> <log>
  python3 tools/cloud_proxy.py --listen 8197 --model "$1" --provider "$2" --zdr --ctx 262144 \
    --ledger "$4" --usd-ceiling "$3" >>"$5" 2>&1 &
  PPID_=$!
  for _ in $(seq 1 20); do python3 -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8197/health',timeout=2)" 2>/dev/null && break; sleep 1; done
}
stop_proxy() { kill "$PPID_" 2>/dev/null; wait "$PPID_" 2>/dev/null; }
kw_suite() {  # kw_suite <arm> <suite> <dir>
  local arm=$1 suite=$2 d=$3 out=$3/$2.json
  local common=(--port 8197 --ctx 262144 --max-tokens 32768 --thinking default)
  [ -s "$out" ] && return 0
  case "$suite" in
    l5|pr1) timeout 7200 python3 tools/run_ps_eval.py --model halogen-qwen3.8-flash-next --external \
              --label "e195-$arm-$suite" --tier "$suite" --out "$out" "${common[@]}" >>"$d/$suite.log" 2>&1 ;;
    writing) timeout 7200 python3 tools/run_writing_eval.py --model halogen-qwen3.8-flash-next --external \
              --label "e195-$arm-writing" --out "$out" "${common[@]}" >>"$d/$suite.log" 2>&1 ;;
    mt-l4|mt-long) timeout 7200 python3 tools/run_multiturn_eval.py --model halogen-qwen3.8-flash-next --external \
              --conversation "${suite#mt-}" --label "e195-$arm-$suite" --out "$out" "${common[@]}" >>"$d/$suite.log" 2>&1 ;;
    h6-date) timeout 7200 python3 tools/run_h6_date_arm.py --model halogen-qwen3.8-flash-next \
              --base-url http://127.0.0.1:8197 --tools on --tier l4-date --label "e195-$arm-h6" --out "$out" \
              --ctx 262144 --max-tokens 32768 --thinking default >>"$d/$suite.log" 2>&1 ;;
  esac
  stamp "$arm $suite rc=$? $(tail -1 "$d/$suite.log" | cut -c1-150)"
}
code_arm() {  # code_arm <bank> <arm> <model> <hosts> <cap> <task dir> <bank jsonl>
  local bk=$1 arm=$2 model=$3 prov=$4 cap=$5 tdir=$6 bj=$7
  local raw=$R/results/e195/coding/$bk/$arm ledger=$R/results/e195/coding/ledger/$arm.jsonl
  mkdir -p "$raw"
  local order body k=0 id f
  order=$(python3 -c "import json,sys;print(json.dumps(sys.argv[1].split(',')))" "$prov")
  body="{\"usage\":{\"include\":true},\"max_tokens\":16000,\"provider\":{\"order\":$order,\"allow_fallbacks\":false,\"zdr\":true,\"data_collection\":\"deny\"}}"
  # The harness cap is cumulative over the arm's ledger; this item may add at most $cap on top of what is spent.
  local hcap; hcap=$(python3 -c "
import json,os
p='$ledger'; s=sum(json.loads(l)['cost_usd'] for l in open(p)) if os.path.exists(p) else 0
print(round(s + $cap + 1.0, 4))")
  mapfile -t IDS < <(python3 -c "import json,sys;[print(json.loads(l)['id']) for l in open(sys.argv[1]) if l.strip()]" "$bj")
  stamp "$arm $bk start ($model via $prov, +\$$cap)"
  local keep=$R/results/e195/transcripts/$bk-$arm
  mkdir -p "$keep/interrupted"
  for id in "${IDS[@]}"; do
    k=$((k + 1)); f=$raw/$id.json
    if [ -s "$f" ]; then
      if grep -qE '"stop_reason": *"(killed|harness-error|no-terminal-record|budget-exhausted)"|"finish_reason": *"abort"' "$f"; then
        mv "$f" "$keep/interrupted/$id.$(date +%H%M%S).json"
      else continue; fi
    fi
    timeout -k 60 3600 python3 tools/coding_harness.py "$model" --task "$R/$tdir/$id.json" \
      --endpoint https://openrouter.ai/api/v1 --api-key env:ORK --timeout 1800 --isolate podman --sampling '{}' \
      --usd-ceiling "$hcap" --ledger "$ledger" --extra-body "$body" --output "$f" >>"$raw/harness.log" 2>&1
    stamp "$arm $bk $k/${#IDS[@]} $id $(python3 -c "import json;r=json.load(open('$f'));print(r['status'],'turns',r['turns'],'cost',round(r['usage']['cost_usd'],4))" 2>&1 | tail -1)"
    grep -q '"budget-exhausted"' "$f" 2>/dev/null && { stamp "$arm $bk: cap reached, arm stops"; break; }
  done
  local n; n=$(python3 -c "import json,glob;print(sum(1 for f in glob.glob('$raw/*.json') if json.load(open(f)).get('passed') is True))")
  stamp "$arm $bk done: $n/${#IDS[@]} passed"
  for x in "$raw"/*.interrupted-*.json; do [ -e "$x" ] && mv "$x" "$keep/interrupted/"; done
  if git check-ignore -q "$keep/probe.json" && python3 tools/strip_task_transcripts.py "$raw" "$keep" >>"$LOG" 2>&1; then
    bank "data(e195): coding $bk arm $arm ($model), $n/${#IDS[@]}" "$raw" "$ledger"
  else stamp "WARNING: strip failed for $arm $bk - NOT banked"; fi
}
mapfile -t NEW < <(grep -v '^#' results/e195/arms3.txt | grep .)

if [ "$1" = eval ]; then
  OLD=("NL|nvidia/nemotron-3.5-lightning|DeepInfra,Fireworks" "G4|google/gemma-4-26b-a4b-it|PrimeIntellect,Io Net"
       "HF|tencent/hy4-flash|Pearl Research,Fireworks" "GF|z-ai/glm-5.3-flash|Nebius,Mistral"
       "GO|openai/gpt-oss-120b|Nebius,Together" "MF|minimax/minimax-m3.1-flash|Nebius,Together"
       "DF|deepseek/deepseek-v4.1-flash-1017|Nebius,Mistral" "Q27|qwen/qwen3.8-27b|Nebius,Cerebras"
       "G53|z-ai/glm-5.3|Nebius,Mistral")
  while pgrep -f "results/e195/kw.sh" >/dev/null; do sleep 60; done   # amendment 2's queue first (port 8196 is its own)
  for spec in "${OLD[@]}"; do
    IFS='|' read -r arm model prov <<<"$spec"
    d=$R/results/e195/kw/$arm
    [ -s "$d/mt-long.json" ] && continue
    fits 0.40 || { stamp "$arm mt-long SKIPPED (budget)"; continue; }
    start_proxy "$model" "$prov" 0.40 "$R/results/e195/kw/ledger/$arm-mtlong.jsonl" "$d/proxy-mtlong.log"
    kw_suite "$arm" mt-long "$d"
    stop_proxy
    bank "data(e195): knowledge-work mt-long rerun at ctx 262144, arm $arm" "$d" "$R/results/e195/kw/ledger/$arm-mtlong.jsonl"
  done
  for spec in "${NEW[@]}"; do
    IFS='|' read -r arm model prov ecap ccap tier <<<"$spec"
    d=$OUT/$arm; mkdir -p "$d"
    ledger=$OUT/ledger/$arm.jsonl
    fits "$ecap" || { stamp "$arm eval SKIPPED (budget: spent $(spent) + $ecap > $LIMIT)"; continue; }
    start_proxy "$model" "$prov" "$ecap" "$ledger" "$d/proxy.log"
    stamp "$arm eval start ($model via $prov, cap \$$ecap, $tier)"
    [ -s "$d/speed.json" ] || { timeout 3600 python3 tools/e195_speed.py --label "$arm" --base http://127.0.0.1:8197 \
        --out "$d/speed.json" >>"$d/speed.log" 2>&1; stamp "$arm speed rc=$? $(tail -1 "$d/speed.log" | cut -c1-150)"; }
    python3 -c "import json,sys;sys.exit(0 if len(json.load(open(sys.argv[1])))>=50 else 1)" "$R/results/e195/memory/out-$arm.json" 2>/dev/null || {
      timeout 7200 python3 tools/run_e170.py --bank spikes/memory-tasks/bank_e170b.json --out results/e195/memory \
        run --arm "$arm" --url http://127.0.0.1:8197/v1/chat/completions --model "$model" >>"$d/memory.log" 2>&1
      stamp "$arm memory rc=$? $(tail -1 "$d/memory.log" | cut -c1-150)"; }
    [ -s "$R/results/tool-use/E33-results-e195-$arm.json" ] && python3 -c "import json,sys;sys.exit(0 if len(json.load(open(sys.argv[1]))['results'])>=36 else 1)" "$R/results/tool-use/E33-results-e195-$arm.json" || {
      timeout 10800 var/tooluse-venv/bin/python3 tools/tooluse_harness_v2.py --base-url http://127.0.0.1:8197 --label "e195-$arm" \
        --model "$model" --runs 3 --max-rounds 4 --max-tokens 32768 --thinking default --resume >>"$d/tooluse.log" 2>&1
      stamp "$arm tool use rc=$? $(tail -1 "$d/tooluse.log" | cut -c1-150)"; }
    for s in l5 pr1 writing mt-l4 mt-long h6-date; do kw_suite "$arm" "$s" "$d"; done
    stop_proxy
    paths=("$d" "$ledger")
    for p in "$R/results/e195/memory/out-$arm.json" "$R/results/tool-use/E33-results-e195-$arm.json"; do [ -e "$p" ] && paths+=("$p"); done
    bank "data(e195): amendment 3 eval arm $arm ($model), spent \$$(python3 -c "import json;print(round(sum(json.loads(l)['cost_usd'] for l in open('$ledger')),4))")" "${paths[@]}"
  done
  stamp "eval queue done"
fi

if [ "$1" = code ]; then
  while pgrep -f "results/e195/coding.sh" >/dev/null; do sleep 60; done
  ORK="$(python3 /opt/vault/tools/vault_get.py SPARKBENCH_OPENROUTER_API_KEY)" || { stamp "FATAL: vault read failed"; exit 1; }
  export ORK
  E154="var/e154-tasks results/e154/bank.jsonl"
  E167="var/e167-tasks results/e167/bank.jsonl"
  run_item() {  # run_item <bank> <arm> <model> <hosts> <cap> <tdir> <bj>
    fits "$5" || { stamp "$2 $1 SKIPPED (budget: spent $(spent) + $5 > $LIMIT)"; return 0; }
    code_arm "$@"
  }
  # G4: its three cap-stopped E154 fixes.
  run_item e154 G4 google/gemma-4-26b-a4b-it "PrimeIntellect,Io Net" 0.50 $E154
  for spec in "${NEW[@]}"; do
    IFS='|' read -r arm model prov ecap ccap tier <<<"$spec"
    [ "$tier" = cheap ] && run_item e154 "$arm" "$model" "$prov" "$ccap" $E154
  done
  for spec in "GF|z-ai/glm-5.3-flash|Nebius,Mistral|2.00" "GO|openai/gpt-oss-120b|Nebius,Together|1.00" \
              "MF|minimax/minimax-m3.1-flash|Nebius,Together|1.50" "DF|deepseek/deepseek-v4.1-flash-1017|Nebius,Mistral|2.00"; do
    IFS='|' read -r arm model prov cap <<<"$spec"
    grep -lq '"budget-exhausted"' "$R/results/e195/coding/e154/$arm"/*.json 2>/dev/null && run_item e154 "$arm" "$model" "$prov" "$cap" $E154
  done
  # Hard bank for every arm at >= 14/15 on E154, cheapest first (eval cap order = price order within the file).
  ALL=("NL|nvidia/nemotron-3.5-lightning|DeepInfra,Fireworks" "G4|google/gemma-4-26b-a4b-it|PrimeIntellect,Io Net"
       "HF|tencent/hy4-flash|Pearl Research,Fireworks" "GF|z-ai/glm-5.3-flash|Nebius,Mistral"
       "GO|openai/gpt-oss-120b|Nebius,Together" "MF|minimax/minimax-m3.1-flash|Nebius,Together"
       "DF|deepseek/deepseek-v4.1-flash-1017|Nebius,Mistral")
  for spec in "${NEW[@]}"; do IFS='|' read -r arm model prov ecap ccap tier <<<"$spec"; ALL+=("$arm|$model|$prov"); done
  for spec in "${ALL[@]}"; do
    IFS='|' read -r arm model prov _ <<<"$spec"
    n=$(python3 -c "import json,glob;print(sum(1 for f in glob.glob('$R/results/e195/coding/e154/$arm/*.json') if json.load(open(f)).get('passed') is True))")
    [ "$n" -ge 14 ] && run_item e167 "$arm" "$model" "$prov" 2.00 $E167
  done
  # Flagship coding last, with whatever the guard allows.
  for spec in "${NEW[@]}"; do
    IFS='|' read -r arm model prov ecap ccap tier <<<"$spec"
    [ "$tier" = flagship ] && run_item e154 "$arm" "$model" "$prov" "$ccap" $E154
  done
  unset ORK
  stamp "code queue done"
fi
