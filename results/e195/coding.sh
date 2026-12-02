#!/usr/bin/env bash
# File: results/e195/coding.sh
# Purpose: E195 amendment 1 - the coding ladder (E154 -> E156 -> E167 banks) on nine OpenRouter arms, cheapest first.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: Per bank, per arm: run tools/coding_harness.py on every task (OpenRouter direct, vault key in env, pinned
# ZDR hosts, no fallbacks, per-arm ledger + ceiling across banks), gate on the previous bank's pass count, strip
# transcripts into gitignored results/e195/transcripts/, commit + push the stripped task files. Rerun to resume:
# finished task files are skipped, interrupted ones rerun. Prereg results/e195-amendment-1.md.
# The harness CostLedger refuses a call when spent + $1.00 reserve > ceiling, so it is given cap + 1.00: spending
# stops once the arm has spent its cap (overshoot at most one call).
set -u
R=/home/bench/sparkbench
cd "$R" || exit 1
OUT=$R/results/e195/coding
LOG=$OUT/run.log
mkdir -p "$OUT/ledger"
ARMS=(   # amendment 1b (owner 2026-12-01 ~21:00Z): E154 bank only, seven arms, caps sized to the $15
  "NL|nvidia/nemotron-3.5-lightning|DeepInfra,Fireworks|0.90"
  "G4|google/gemma-4-26b-a4b-it|PrimeIntellect,Io Net|0.90"
  "HF|tencent/hy4-flash|Pearl Research,Fireworks|0.80"
  "GF|z-ai/glm-5.3-flash|Nebius,Mistral|1.20"
  "GO|openai/gpt-oss-120b|Nebius,Together|1.00"
  "MF|minimax/minimax-m3.1-flash|Nebius,Together|1.20"
  "DF|deepseek/deepseek-v4.1-flash-1017|Nebius,Mistral|1.70"
)
# bank|task dir|bank jsonl|previous bank|gate (min passes on previous bank)
BANKS=(
  "e154|var/e154-tasks|results/e154/bank.jsonl||0"
)
stamp() { printf '%s %s\n' "$(date -u +%H:%M:%SZ)" "$*" | tee -a "$LOG"; }
passes() { python3 -c "import json,glob,sys;print(sum(1 for f in glob.glob(sys.argv[1]+'/*.json') if '.interrupted-' not in f and json.load(open(f)).get('passed') is True))" "$1"; }
ORK="$(python3 /opt/vault/tools/vault_get.py SPARKBENCH_OPENROUTER_API_KEY)" || { stamp "FATAL: vault read failed"; exit 1; }
export ORK
for bspec in "${BANKS[@]}"; do
  IFS='|' read -r bank tdir bjsonl prev gate <<<"$bspec"
  mapfile -t IDS < <(python3 -c "import json,sys;[print(json.loads(l)['id']) for l in open(sys.argv[1]) if l.strip()]" "$bjsonl")
  for spec in "${ARMS[@]}"; do
    IFS='|' read -r arm model prov cap <<<"$spec"
    [ -n "${ONLY:-}" ] && [ "$arm" != "$ONLY" ] && continue
    if [ -n "$prev" ]; then
      p=$(passes "$OUT/$prev/$arm")
      [ "$p" -ge "$gate" ] || { stamp "$arm $bank: gated out ($prev passes $p < $gate)"; continue; }
    fi
    raw=$OUT/$bank/$arm; mkdir -p "$raw"
    ledger=$OUT/ledger/$arm.jsonl
    order=$(python3 -c "import json,sys;print(json.dumps(sys.argv[1].split(',')))" "$prov")
    body="{\"usage\":{\"include\":true},\"max_tokens\":16000,\"provider\":{\"order\":$order,\"allow_fallbacks\":false,\"zdr\":true,\"data_collection\":\"deny\"}}"
    stamp "$arm $bank start ($model via $prov, ceiling \$$cap, ${#IDS[@]} tasks)"
    k=0
    for id in "${IDS[@]}"; do
      k=$((k + 1))
      f=$raw/$id.json
      if [ -s "$f" ]; then
        if grep -qE '"stop_reason": *"(killed|harness-error|no-terminal-record|budget-exhausted)"|"finish_reason": *"abort"' "$f"; then
          mv "$f" "$raw/$id.interrupted-$(date +%H%M%S).json"
        else continue; fi
      fi
      timeout -k 60 2700 python3 tools/coding_harness.py "$model" --task "$R/$tdir/$id.json" \
        --endpoint https://openrouter.ai/api/v1 --api-key env:ORK --timeout 1200 --isolate podman --sampling '{}' \
        --usd-ceiling "$(python3 -c "print(round($cap + 1.0, 2))")" --ledger "$ledger" --extra-body "$body" --output "$f" >>"$raw/harness.log" 2>&1
      rc=$?
      stamp "$arm $bank $k/${#IDS[@]} $id rc=$rc $(python3 -c "import json;r=json.load(open('$f'));print(r['status'],'turns',r['turns'],'wall',round(r['wall_time']),'s cost',round(r['usage']['cost_usd'],4))" 2>&1 | tail -1)"
      if grep -q BudgetExceeded "$raw/harness.log"; then stamp "$arm: ceiling reached - arm stops"; break; fi
    done
    stamp "$arm $bank done: $(passes "$raw")/${#IDS[@]} passed"
    keep=$R/results/e195/transcripts/$bank-$arm
    if git check-ignore -q "$keep/probe.json" && python3 tools/strip_task_transcripts.py "$raw" "$keep" >>"$LOG" 2>&1; then
      git add "$raw" "$ledger" "$LOG" && git commit -q -m "data(e195): coding $bank arm $arm ($model), $(passes "$raw")/${#IDS[@]}" -- "$raw" "$ledger" "$LOG" \
        && git push -q && stamp "banked $arm $bank" || stamp "WARNING: banking $arm $bank failed"
    else stamp "WARNING: strip/ignore check failed for $arm $bank - NOT banked"; fi
  done
done
unset ORK
stamp "coding ladder done"
