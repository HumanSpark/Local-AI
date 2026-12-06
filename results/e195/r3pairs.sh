#!/usr/bin/env bash
# File: results/e195/r3pairs.sh
# Purpose: E195 amendment 3c - coding runs that complete TRUE cloud-vs-local pairs (same model, same bank, same task timeout as the local run).
# Project: sparkbench | Date: 2026-12-01
#
# r3eval.sh PORT ARM...: same functions, guard and outputs as r3.sh (copied, not changed); only the port and the arm list differ.
# Overview (r3.sh): Two queues, run as `r3.sh eval` and `r3.sh code` (each in its own background shell).
#   eval: (1) mt-long rerun at --ctx 262144 for the nine amendment-2 arms, then (2) each new arm in
#         results/e195/arms3.txt, in file order: speed, memory, tool use and the light knowledge-work set, all through one
#         tools/cloud_proxy.py on 127.0.0.1:$PORT with that arm's eval cap.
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
PORT=0
LOG=$OUT/run-pairs.log
mkdir -p "$OUT/ledger"
LIMIT=60.00   # amendment 3k (2026-12-03 ~03:05Z): owner chose "Raise cap to $60" (E197 used well under $10, so USD 70 total holds). Was 50.00 per amendment 3j (2026-12-02 ~16:15Z): owner added $20 (total held as USD 70 hard): E195 up to $50, E197 up to $20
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
  python3 tools/cloud_proxy.py --listen $PORT --model "$1" --provider "$2" --zdr --ctx 262144 \
    --ledger "$4" --usd-ceiling "$3" >>"$5" 2>&1 &
  PPID_=$!
  for _ in $(seq 1 20); do python3 -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:$PORT/health',timeout=2)" 2>/dev/null && break; sleep 1; done
}
stop_proxy() { kill "$PPID_" 2>/dev/null; wait "$PPID_" 2>/dev/null; }
kw_suite() {  # kw_suite <arm> <suite> <dir>
  local arm=$1 suite=$2 d=$3 out=$3/$2.json
  local common=(--port $PORT --ctx 262144 --max-tokens 32768 --thinking default)
  [ -s "$out" ] && return 0
  case "$suite" in
    l5|pr1) timeout 7200 python3 tools/run_ps_eval.py --model halogen-qwen3.8-flash-next --external \
              --label "e195-$arm-$suite" --tier "$suite" --out "$out" "${common[@]}" >>"$d/$suite.log" 2>&1 ;;
    writing) timeout 7200 python3 tools/run_writing_eval.py --model halogen-qwen3.8-flash-next --external \
              --label "e195-$arm-writing" --out "$out" "${common[@]}" >>"$d/$suite.log" 2>&1 ;;
    mt-l4|mt-long) timeout 7200 python3 tools/run_multiturn_eval.py --model halogen-qwen3.8-flash-next --external \
              --conversation "${suite#mt-}" --label "e195-$arm-$suite" --out "$out" "${common[@]}" >>"$d/$suite.log" 2>&1 ;;
    h6-date) timeout 7200 python3 tools/run_h6_date_arm.py --model halogen-qwen3.8-flash-next \
              --base-url http://127.0.0.1:$PORT --tools on --tier l4-date --label "e195-$arm-h6" --out "$out" \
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
    timeout -k 60 $((${TASK_TIMEOUT:-1800} + 1800)) python3 tools/coding_harness.py "$model" --task "$R/$tdir/$id.json" \
      --endpoint https://openrouter.ai/api/v1 --api-key env:ORK --timeout "${TASK_TIMEOUT:-1800}" --isolate podman --sampling '{}' \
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

# Waits for the amendment-3 code queue's cheap-arm coding to reach these arms, so two harness runs never share a ledger.
ORK="$(python3 /opt/vault/tools/vault_get.py SPARKBENCH_OPENROUTER_API_KEY)" || { stamp "FATAL: vault read failed"; exit 1; }
export ORK
E154="var/e154-tasks results/e154/bank.jsonl"
E167="var/e167-tasks results/e167/bank.jsonl"
item() {  # item <bank> <arm> <model> <hosts> <cap> <timeout> <tdir> <bj>
  local bk=$1 arm=$2 model=$3 prov=$4 cap=$5 to=$6; shift 6
  fits "$cap" || { stamp "$arm $bk SKIPPED (budget: spent $(spent) + $cap > $LIMIT)"; return 0; }
  TASK_TIMEOUT=$to code_arm "$bk" "$arm" "$model" "$prov" "$cap" "$@"
}
# 1. Same-model pairs on the E154 bank (local results: E154 T27/Q/QN, E176 LG).
item e154 Q27  qwen/qwen3.8-27b                  "Nebius,Cerebras"  2.00 1200 $E154
item e154 QC30 qwen/qwen3-coder-30b-a3b-instruct "Amazon Bedrock"   0.60 1200 $E154
item e154 QCN  qwen/qwen3-coder-next             "Parasail"         0.80 1200 $E154
item e154 L32  inclusionai/ling-3.2-air          "Featherless"      1.00 1200 $E154
# 2. Same-model pairs on the E167 bank, at the local runs' 3600 s per task (E167 production 5/10, E171 Hy4-Flash 3/10).
#    Q38F (production's model) waits for its E154 run in the code queue so the arm's ledger is not shared.
until grep -qE "Q38F e154 (done|SKIPPED)" results/e195/r3/run-code.log 2>/dev/null; do sleep 120; done
item e167 Q38F qwen/qwen3.8-flash "Featherless" 2.00 3600 $E167
unset ORK
stamp "pairs queue done"
